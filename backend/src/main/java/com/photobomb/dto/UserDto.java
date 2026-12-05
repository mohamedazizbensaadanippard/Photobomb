package com.photobomb.dto;

import com.photobomb.model.User;

import java.time.LocalDateTime;

// Ce que l'API renvoie d'un utilisateur (jamais le mot de passe)
public record UserDto(Long id, String nom, String alias, String email,
                      String photoProfil, String role, LocalDateTime dateInscription) {

    public static UserDto de(User u) {
        return new UserDto(u.getId(), u.getNom(), u.getAlias(), u.getEmail(),
                u.getPhotoProfil(), u.getRole(), u.getDateInscription());
    }
}
