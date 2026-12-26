package com.photobomb.controller;

import com.photobomb.model.Commentaire;
import com.photobomb.service.CommentaireService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

// Sprint 3 : commentaires sur les photos.
// userId vient du jeton JWT (mis dans la requete par JwtInterceptor).
@RestController
@RequestMapping("/api")
public class CommentaireController {

    private final CommentaireService commentaireService;

    public CommentaireController(CommentaireService commentaireService) {
        this.commentaireService = commentaireService;
    }

    // GET /api/photos/5/commentaires
    @GetMapping("/photos/{photoId}/commentaires")
    public List<Commentaire> lister(@PathVariable Long photoId) {
        return commentaireService.lister(photoId);
    }

    // POST /api/photos/5/commentaires   body : { "texte": "Belle photo !" }
    @PostMapping("/photos/{photoId}/commentaires")
    public ResponseEntity<?> ajouter(@PathVariable Long photoId,
                                     @RequestBody Map<String, String> body,
                                     @RequestAttribute("userId") Long userId) {
        try {
            Commentaire commentaire = commentaireService.ajouter(photoId, userId, body.get("texte"));
            return ResponseEntity.status(HttpStatus.CREATED).body(commentaire);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // DELETE /api/commentaires/8   (seulement l'auteur)
    @DeleteMapping("/commentaires/{id}")
    public ResponseEntity<?> supprimer(@PathVariable Long id, @RequestAttribute("userId") Long userId) {
        try {
            if (commentaireService.supprimer(id, userId)) {
                return ResponseEntity.noContent().build();
            }
            return ResponseEntity.notFound().build();
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", e.getMessage()));
        }
    }
}
