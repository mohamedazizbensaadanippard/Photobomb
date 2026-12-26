package com.photobomb.service;

import com.photobomb.model.Photo;
import com.photobomb.model.Album;
import com.photobomb.model.User;
import com.photobomb.repository.UserRepository;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;
import java.util.ArrayList;
import java.time.LocalDate;
import com.photobomb.repository.AlbumRepository;
import com.photobomb.repository.PhotoRepository;
import com.photobomb.repository.CommentaireRepository;
import com.photobomb.model.Commentaire;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Optional;

@Service
public class PhotoService {

    private final PhotoRepository photoRepository;
    private final AlbumRepository albumRepository;
    private final UserRepository userRepository;
    private final CommentaireRepository commentaireRepository;

    public PhotoService(PhotoRepository photoRepository, AlbumRepository albumRepository,
                        UserRepository userRepository, CommentaireRepository commentaireRepository) {
        this.commentaireRepository = commentaireRepository;
        this.photoRepository = photoRepository;
        this.albumRepository = albumRepository;
        this.userRepository = userRepository;
    }

    public List<Photo> lister(Long userId) {
        return photoRepository.findByProprietaireIdOrderByDateUploadDesc(userId);
    }

    public List<Photo> chercher(Long userId, String mot) {
        // Sprint 2 : on cherche aussi dans les mots-cles
        if (mot == null || mot.isBlank()) {
            return photoRepository.findByProprietaireIdOrderByDateUploadDesc(userId);
        }
        return photoRepository.rechercher(userId, mot.trim());
    }

    // Sprint 2 : mettre une photo dans un album (albumId null = la sortir de son album)
    public Optional<Photo> changerAlbum(Long photoId, Long albumId) {
        Optional<Photo> trouvee = photoRepository.findById(photoId);
        if (trouvee.isEmpty()) {
            return Optional.empty();
        }
        Photo photo = trouvee.get();
        if (albumId == null) {
            photo.setAlbum(null);
        } else {
            Album album = albumRepository.findById(albumId)
                    .orElseThrow(() -> new IllegalArgumentException("Album introuvable"));
            // l'album doit appartenir au proprietaire de la photo
            if (photo.getProprietaire() != null && album.getProprietaire() != null
                    && !photo.getProprietaire().getId().equals(album.getProprietaire().getId())) {
                throw new IllegalArgumentException("Cet album n'est pas le votre");
            }
            photo.setAlbum(album);
        }
        return Optional.of(photoRepository.save(photo));
    }

    public Optional<Photo> trouver(Long id) {
        return photoRepository.findById(id);
    }

    public Optional<Photo> modifier(Long id, String description, String motsCles) {
        return photoRepository.findById(id).map(photo -> {
            photo.setDescription(description);
            photo.setMotsCles(motsCles);
            return photoRepository.save(photo);
        });
    }

    public boolean supprimer(Long id) {
        if (!photoRepository.existsById(id)) {
            return false;
        }
        // Sprint 3 : on supprime d'abord les commentaires de la photo
        for (Commentaire c : commentaireRepository.findByPhotoIdOrderByDateCommentaireAsc(id)) {
            commentaireRepository.delete(c);
        }
        photoRepository.deleteById(id);
        return true;
    }

    // Upload : le fichier est copie dans uploads/ (nom unique) et une ligne est ajoutee en base
    // albumId (facultatif) : la photo est rangee directement dans cet album
    public Photo uploader(Long userId, MultipartFile fichier, String description, String motsCles, Long albumId)
            throws IOException {
        if (fichier == null || fichier.isEmpty()) {
            throw new IllegalArgumentException("Aucun fichier recu");
        }
        String type = fichier.getContentType();
        if (type == null || !type.startsWith("image/")) {
            throw new IllegalArgumentException("Le fichier doit etre une image");
        }
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable"));

        // on garde seulement l'extension d'origine (.jpg, .png...)
        String original = fichier.getOriginalFilename() == null ? "" : fichier.getOriginalFilename();
        int point = original.lastIndexOf('.');
        String extension = point >= 0 ? original.substring(point).toLowerCase() : "";
        String nomFichier = UUID.randomUUID() + extension;

        Path dossier = Paths.get("uploads");
        Files.createDirectories(dossier);
        Files.copy(fichier.getInputStream(), dossier.resolve(nomFichier), StandardCopyOption.REPLACE_EXISTING);

        Photo photo = new Photo();
        photo.setNomFichier(nomFichier);
        photo.setDescription(description != null && !description.isBlank() ? description : original);
        photo.setMotsCles(motsCles);
        photo.setProprietaire(user);
        photo.setFormat(extension.replace(".", ""));  // ".jpg" -> "jpg"
        photo.setTaille(fichier.getSize());
        if (albumId != null) {
            Album album = albumRepository.findById(albumId)
                    .orElseThrow(() -> new IllegalArgumentException("Album introuvable"));
            photo.setAlbum(album);
        }
        return photoRepository.save(photo);
    }

    // Recherche par metadonnees : une periode (date de la photo) et un format de fichier.
    // Chaque filtre est facultatif : s'il est vide (null), on ne le prend pas en compte.
    public List<Photo> chercherParMetadonnees(Long userId, LocalDate dateDebut, LocalDate dateFin, String format) {
        List<Photo> resultat = new ArrayList<>();
        for (Photo photo : lister(userId)) {
            // date de prise de vue si elle existe, sinon date d'ajout
            LocalDate date;
            if (photo.getDatePriseDeVue() != null) {
                date = photo.getDatePriseDeVue();
            } else {
                date = photo.getDateUpload().toLocalDate();
            }
            if (dateDebut != null && date.isBefore(dateDebut)) {
                continue;
            }
            if (dateFin != null && date.isAfter(dateFin)) {
                continue;
            }

            // format : celui enregistre a l'upload, sinon l'extension du nom du fichier
            String formatPhoto = photo.getFormat();
            if (formatPhoto == null) {
                String nom = photo.getNomFichier();
                formatPhoto = nom.substring(nom.lastIndexOf('.') + 1);
            }
            if (format != null && !format.isEmpty() && !format.equalsIgnoreCase(formatPhoto)) {
                continue;
            }

            resultat.add(photo);
        }
        return resultat;
    }
}
