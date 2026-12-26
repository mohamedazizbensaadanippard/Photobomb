package com.photobomb.controller;

import com.photobomb.model.User;
import com.photobomb.service.JwtService;
import com.photobomb.service.UserService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserService userService;
    private final JwtService jwtService;

    public AuthController(UserService userService, JwtService jwtService) {
        this.userService = userService;
        this.jwtService = jwtService;
    }

    // POST /api/auth/register
    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody User user) {
        try {
            User cree = userService.inscrire(user);
            return ResponseEntity.status(HttpStatus.CREATED).body(cree);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // POST /api/auth/login   body : { "email": "...", "motDePasse": "..." }
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> body) {
        User user = userService.connecter(body.get("email"), body.get("motDePasse"));
        if (user == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("message", "Identifiants incorrects"));
        }
        // Sprint 2 : on renvoie les infos de l'utilisateur + le token JWT
        Map<String, Object> reponse = new LinkedHashMap<>();
        reponse.put("id", user.getId());
        reponse.put("nom", user.getNom());
        reponse.put("alias", user.getAlias());
        reponse.put("email", user.getEmail());
        reponse.put("role", user.getRole());
        reponse.put("dateInscription", user.getDateInscription());
        reponse.put("bio", user.getBio());
        reponse.put("photoProfil", user.getPhotoProfil());
        reponse.put("token", jwtService.genererToken(user.getId(), user.getEmail()));
        return ResponseEntity.ok(reponse);
    }
}
