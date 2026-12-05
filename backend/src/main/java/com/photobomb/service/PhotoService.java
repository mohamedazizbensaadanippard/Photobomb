package com.photobomb.service;

import com.photobomb.exception.AccesRefuseException;
import com.photobomb.exception.RessourceIntrouvableException;
import com.photobomb.model.Photo;
import com.photobomb.model.User;
import com.photobomb.repository.PhotoRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;

@Service
public class PhotoService {

    private static final int TAILLE_MAX = 100;

    private final PhotoRepository photoRepository;
    private final FileStorageService stockage;

    public PhotoService(PhotoRepository photoRepository, FileStorageService stockage) {
        this.photoRepository = photoRepository;
        this.stockage = stockage;
    }

    // page >= 0, size entre 1 et 100
    private Pageable pagination(int page, int size) {
        return PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), TAILLE_MAX));
    }

    public Page<Photo> lister(User user, int page, int size) {
        return photoRepository.findByProprietaireIdOrderByDateUploadDescIdDesc(user.getId(), pagination(page, size));
    }

    public Page<Photo> chercher(User user, String mot, int page, int size) {
        return photoRepository.findByProprietaireIdAndDescriptionContainingIgnoreCaseOrderByDateUploadDescIdDesc(
                user.getId(), mot, pagination(page, size));
    }

    // Renvoie la photo si elle existe (404) et appartient a l'utilisateur (403)
    public Photo trouver(Long id, User user) {
        Photo photo = photoRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException("Photo introuvable"));
        if (photo.getProprietaire() == null || !photo.getProprietaire().getId().equals(user.getId())) {
            throw new AccesRefuseException();
        }
        return photo;
    }

    public Photo modifier(Long id, User user, String description, String motsCles) {
        Photo photo = trouver(id, user);
        photo.setDescription(description);
        photo.setMotsCles(motsCles);
        return photoRepository.save(photo);
    }

    // Supprime la ligne en base ET le fichier sur le disque
    public void supprimer(Long id, User user) {
        Photo photo = trouver(id, user);
        photoRepository.delete(photo);
        stockage.supprimer(photo.getNomFichier());
    }

    // Upload : enregistre le fichier dans uploads/ puis la ligne en base
    public Photo uploader(User proprietaire, MultipartFile fichier, String description, String motsCles,
                          LocalDate datePriseDeVue) {
        if (description != null && description.length() > 255) {
            throw new IllegalArgumentException("La description ne doit pas dépasser 255 caractères");
        }
        if (motsCles != null && motsCles.length() > 255) {
            throw new IllegalArgumentException("Les mots-clés ne doivent pas dépasser 255 caractères");
        }

        String nomFichier = stockage.enregistrer(fichier);

        Photo photo = new Photo();
        photo.setNomFichier(nomFichier);
        photo.setDescription(description);
        photo.setMotsCles(motsCles);
        photo.setDatePriseDeVue(datePriseDeVue);
        photo.setProprietaire(proprietaire);

        try {
            return photoRepository.save(photo);
        } catch (RuntimeException e) {
            stockage.supprimer(nomFichier); // pas de fichier orphelin si la base refuse
            throw e;
        }
    }
}
