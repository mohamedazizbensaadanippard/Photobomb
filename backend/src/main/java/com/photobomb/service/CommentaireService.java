package com.photobomb.service;

import com.photobomb.model.Commentaire;
import com.photobomb.model.Photo;
import com.photobomb.model.User;
import com.photobomb.repository.CommentaireRepository;
import com.photobomb.repository.PhotoRepository;
import com.photobomb.repository.UserRepository;
import org.springframework.stereotype.Service;
import java.util.List;

// Sprint 3 : ajouter, lister et supprimer les commentaires d'une photo
@Service
public class CommentaireService {

    private final CommentaireRepository commentaireRepository;
    private final PhotoRepository photoRepository;
    private final UserRepository userRepository;

    public CommentaireService(CommentaireRepository commentaireRepository,
                              PhotoRepository photoRepository,
                              UserRepository userRepository) {
        this.commentaireRepository = commentaireRepository;
        this.photoRepository = photoRepository;
        this.userRepository = userRepository;
    }

    // Renvoie les commentaires d'une photo
    public List<Commentaire> lister(Long photoId) {
        return commentaireRepository.findByPhotoIdOrderByDateCommentaireAsc(photoId);
    }

    // Ajoute un commentaire : le texte ne doit pas etre vide
    public Commentaire ajouter(Long photoId, Long userId, String texte) {
        if (texte == null || texte.isBlank()) {
            throw new IllegalArgumentException("Le commentaire est vide");
        }
        if (texte.length() > 500) {
            throw new IllegalArgumentException("Le commentaire ne doit pas depasser 500 caracteres");
        }
        Photo photo = photoRepository.findById(photoId)
                .orElseThrow(() -> new IllegalArgumentException("Photo introuvable"));
        User auteur = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable"));

        Commentaire commentaire = new Commentaire();
        commentaire.setTexte(texte.trim());
        commentaire.setPhoto(photo);
        commentaire.setAuteur(auteur);
        return commentaireRepository.save(commentaire);
    }

    // Supprime un commentaire : seul son auteur a le droit.
    // Renvoie false si le commentaire n'existe pas.
    public boolean supprimer(Long id, Long userId) {
        Commentaire commentaire = commentaireRepository.findById(id).orElse(null);
        if (commentaire == null) {
            return false;
        }
        if (!commentaire.getAuteur().getId().equals(userId)) {
            throw new IllegalArgumentException("Vous ne pouvez supprimer que vos propres commentaires");
        }
        commentaireRepository.delete(commentaire);
        return true;
    }
}
