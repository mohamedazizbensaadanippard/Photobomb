package com.photobomb.service;

import com.photobomb.model.Album;
import com.photobomb.model.Photo;
import com.photobomb.model.User;
import com.photobomb.repository.AlbumRepository;
import com.photobomb.repository.PhotoRepository;
import com.photobomb.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
public class AlbumService {

    private final AlbumRepository albumRepository;
    private final PhotoRepository photoRepository;
    private final UserRepository userRepository;

    public AlbumService(AlbumRepository albumRepository,
                        PhotoRepository photoRepository,
                        UserRepository userRepository) {
        this.albumRepository = albumRepository;
        this.photoRepository = photoRepository;
        this.userRepository = userRepository;
    }

    // Liste les albums d'un utilisateur, avec pour chacun le nombre de photos et la couverture
    public List<Album> lister(Long userId) {
        List<Album> albums = albumRepository.findByProprietaireId(userId);
        for (Album album : albums) {
            completer(album);
        }
        return albums;
    }

    // Calcule les champs qui ne sont pas en base : nombre de photos, apercu et couverture
    private void completer(Album album) {
        List<Photo> photos = photoRepository.findByAlbumIdOrderByDateUploadDesc(album.getId());
        album.setPhotoCount(photos.size());
        // les 8 photos les plus recentes, pour la pellicule
        List<String> apercu = new ArrayList<>();
        for (int i = 0; i < photos.size() && i < 8; i++) {
            apercu.add(photos.get(i).getNomFichier());
        }
        album.setApercu(apercu);
        if (album.getCouvertureFichier() != null) {
            // couverture choisie par l'utilisateur
            album.setCouverture(album.getCouvertureFichier());
        } else if (!photos.isEmpty()) {
            // sinon : la photo la plus recente de l'album
            album.setCouverture(photos.get(0).getNomFichier());
        } else {
            album.setCouverture(null);
        }
    }

    public Album creer(Album album, Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable"));
        album.setProprietaire(user);
        return albumRepository.save(album);
    }

    // Sprint 2 : renommer un album
    public Optional<Album> renommer(Long id, String nom) {
        if (nom == null || nom.isBlank()) {
            throw new IllegalArgumentException("Le nom de l'album est obligatoire");
        }
        return albumRepository.findById(id).map(album -> {
            album.setNom(nom.trim());
            return albumRepository.save(album);
        });
    }

    // Sprint 2 : les photos d'un album (Optional vide si l'album n'existe pas)
    public Optional<List<Photo>> photosDe(Long albumId) {
        if (!albumRepository.existsById(albumId)) {
            return Optional.empty();
        }
        return Optional.of(photoRepository.findByAlbumIdOrderByDateUploadDesc(albumId));
    }

    // Changer la couverture : l'image est enregistree dans uploads/ (ce n'est pas une photo de l'album)
    public Optional<Album> changerCouverture(Long id, MultipartFile fichier) throws IOException {
        if (fichier == null || fichier.isEmpty()) {
            throw new IllegalArgumentException("Aucun fichier recu");
        }
        String type = fichier.getContentType();
        if (type == null || !type.startsWith("image/")) {
            throw new IllegalArgumentException("Le fichier doit etre une image");
        }
        Optional<Album> trouve = albumRepository.findById(id);
        if (trouve.isEmpty()) {
            return Optional.empty();
        }
        String original = fichier.getOriginalFilename() == null ? "" : fichier.getOriginalFilename();
        int point = original.lastIndexOf('.');
        String extension = point >= 0 ? original.substring(point).toLowerCase() : "";
        String nomFichier = "couverture-" + UUID.randomUUID() + extension;

        Path dossier = Paths.get("uploads");
        Files.createDirectories(dossier);
        Files.copy(fichier.getInputStream(), dossier.resolve(nomFichier), StandardCopyOption.REPLACE_EXISTING);

        Album album = trouve.get();
        album.setCouvertureFichier(nomFichier);
        return Optional.of(albumRepository.save(album));
    }

    // Revenir a la couverture automatique (derniere photo)
    public Optional<Album> retirerCouverture(Long id) {
        return albumRepository.findById(id).map(album -> {
            album.setCouvertureFichier(null);
            return albumRepository.save(album);
        });
    }

    public boolean supprimer(Long id) {
        if (!albumRepository.existsById(id)) {
            return false;
        }
        // on garde les photos : elles n'ont simplement plus d'album
        for (Photo p : photoRepository.findByAlbumId(id)) {
            p.setAlbum(null);
            photoRepository.save(p);
        }
        albumRepository.deleteById(id);
        return true;
    }

    // ---------- Sprint 3 : partage d'un album ----------

    // Partage l'album avec l'utilisateur qui a cet email (seul le proprietaire peut le faire)
    public Album partager(Long albumId, Long userIdConnecte, String email) {
        Album album = albumRepository.findById(albumId)
                .orElseThrow(() -> new IllegalArgumentException("Album introuvable"));
        if (!album.getProprietaire().getId().equals(userIdConnecte)) {
            throw new IllegalArgumentException("Seul le proprietaire peut partager cet album");
        }
        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException("L'email est obligatoire");
        }
        User invite = userRepository.findByEmail(email.trim())
                .orElseThrow(() -> new IllegalArgumentException("Aucun utilisateur avec cet email"));
        if (invite.getId().equals(userIdConnecte)) {
            throw new IllegalArgumentException("Vous ne pouvez pas partager un album avec vous-meme");
        }
        for (User u : album.getPartageAvec()) {
            if (u.getId().equals(invite.getId())) {
                throw new IllegalArgumentException("L'album est deja partage avec cet utilisateur");
            }
        }
        album.getPartageAvec().add(invite);
        return albumRepository.save(album);
    }

    // Retire le partage avec un utilisateur (seul le proprietaire peut le faire)
    public Album retirerPartage(Long albumId, Long userIdConnecte, Long userIdInvite) {
        Album album = albumRepository.findById(albumId)
                .orElseThrow(() -> new IllegalArgumentException("Album introuvable"));
        if (!album.getProprietaire().getId().equals(userIdConnecte)) {
            throw new IllegalArgumentException("Seul le proprietaire peut modifier le partage");
        }
        User aRetirer = null;
        for (User u : album.getPartageAvec()) {
            if (u.getId().equals(userIdInvite)) {
                aRetirer = u;
            }
        }
        if (aRetirer != null) {
            album.getPartageAvec().remove(aRetirer);
        }
        return albumRepository.save(album);
    }

    // Les albums que d'autres utilisateurs ont partages avec moi
    public List<Album> albumsPartagesAvec(Long userId) {
        List<Album> albums = albumRepository.findByPartageAvecId(userId);
        for (Album album : albums) {
            completer(album);
        }
        return albums;
    }

    // Vrai si l'utilisateur peut voir l'album : il en est le proprietaire ou l'album est partage avec lui
    public boolean peutVoir(Long albumId, Long userId) {
        Album album = albumRepository.findById(albumId).orElse(null);
        if (album == null || userId == null) {
            return false;
        }
        if (album.getProprietaire().getId().equals(userId)) {
            return true;
        }
        for (User u : album.getPartageAvec()) {
            if (u.getId().equals(userId)) {
                return true;
            }
        }
        return false;
    }

    // Un album (avec ses chiffres), ou null s'il n'existe pas
    public Album trouver(Long albumId) {
        Album album = albumRepository.findById(albumId).orElse(null);
        if (album != null) {
            completer(album);
        }
        return album;
    }
}
