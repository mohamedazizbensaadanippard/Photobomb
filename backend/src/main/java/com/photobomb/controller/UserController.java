package com.photobomb.controller;

import com.photobomb.model.User;
import com.photobomb.service.UserService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.util.Map;

// Gestion du profil. Chaque utilisateur ne peut modifier que SON profil :
// on compare l'id de l'URL avec l'id du token JWT (mis par JwtInterceptor dans "userId").
@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    private boolean pasLeMeme(Long id, Long userIdToken) {
        return userIdToken == null || !userIdToken.equals(id);
    }

    private ResponseEntity<?> interdit() {
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(Map.of("message", "Vous ne pouvez modifier que votre propre profil"));
    }

    // GET /api/users/1
    @GetMapping("/{id}")
    public ResponseEntity<?> voir(@PathVariable Long id) {
        return userService.trouver(id)
                .<ResponseEntity<?>>map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // PUT /api/users/1   body : { "nom", "alias", "email", "bio" }
    @PutMapping("/{id}")
    public ResponseEntity<?> modifier(@PathVariable Long id, @RequestBody Map<String, String> body,
                                      @RequestAttribute(value = "userId", required = false) Long userIdToken) {
        if (pasLeMeme(id, userIdToken)) return interdit();
        try {
            User user = userService.modifierProfil(id, body.get("nom"), body.get("alias"),
                    body.get("email"), body.get("bio"));
            return ResponseEntity.ok(user);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // PUT /api/users/1/password   body : { "ancien": "...", "nouveau": "..." }
    @PutMapping("/{id}/password")
    public ResponseEntity<?> motDePasse(@PathVariable Long id, @RequestBody Map<String, String> body,
                                        @RequestAttribute(value = "userId", required = false) Long userIdToken) {
        if (pasLeMeme(id, userIdToken)) return interdit();
        try {
            userService.changerMotDePasse(id, body.get("ancien"), body.get("nouveau"));
            return ResponseEntity.ok(Map.of("message", "Mot de passe modifie"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // POST /api/users/1/photo   (multipart/form-data, champ "file")
    @PostMapping("/{id}/photo")
    public ResponseEntity<?> photo(@PathVariable Long id, @RequestParam("file") MultipartFile fichier,
                                   @RequestAttribute(value = "userId", required = false) Long userIdToken) {
        if (pasLeMeme(id, userIdToken)) return interdit();
        try {
            return ResponseEntity.ok(userService.changerPhoto(id, fichier));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        } catch (IOException e) {
            return ResponseEntity.internalServerError().body(Map.of("message", "Erreur lors de l'enregistrement de l'image"));
        }
    }
}
