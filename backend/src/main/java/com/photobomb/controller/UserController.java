package com.photobomb.controller;

import com.photobomb.dto.AuthResponse;
import com.photobomb.dto.ChangePasswordRequest;
import com.photobomb.dto.UpdateProfileRequest;
import com.photobomb.dto.UserDto;
import com.photobomb.model.User;
import com.photobomb.service.UserService;
import jakarta.validation.Valid;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

// Profil de l'utilisateur connecte (pris dans le token, jamais dans l'URL)
@RestController
@RequestMapping("/api/users/me")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    // GET /api/users/me
    @GetMapping
    public UserDto moi(@AuthenticationPrincipal User user) {
        return UserDto.de(user);
    }

    // PUT /api/users/me   body : { nom, alias, email }  -> renvoie un nouveau token
    @PutMapping
    public AuthResponse modifier(@AuthenticationPrincipal User user, @Valid @RequestBody UpdateProfileRequest req) {
        return userService.modifierProfil(user.getId(), req);
    }

    // PUT /api/users/me/mot-de-passe   body : { ancienMotDePasse, nouveauMotDePasse }
    @PutMapping("/mot-de-passe")
    public ResponseEntity<Void> changerMotDePasse(@AuthenticationPrincipal User user,
                                                  @Valid @RequestBody ChangePasswordRequest req) {
        userService.changerMotDePasse(user.getId(), req);
        return ResponseEntity.noContent().build();
    }

    // POST /api/users/me/photo-profil (multipart/form-data, champ "fichier")
    @PostMapping(value = "/photo-profil", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public UserDto changerPhotoProfil(@AuthenticationPrincipal User user,
                                      @RequestParam("fichier") MultipartFile fichier) {
        return UserDto.de(userService.changerPhotoProfil(user.getId(), fichier));
    }
}
