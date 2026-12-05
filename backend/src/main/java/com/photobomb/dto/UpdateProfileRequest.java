package com.photobomb.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.Locale;

// Corps de PUT /api/users/me
public record UpdateProfileRequest(
        @NotBlank(message = "Le nom est obligatoire")
        @Size(max = 100, message = "Le nom ne doit pas dépasser 100 caractères")
        String nom,

        @NotBlank(message = "L'alias est obligatoire")
        @Size(max = 50, message = "L'alias ne doit pas dépasser 50 caractères")
        String alias,

        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "L'email n'est pas valide")
        String email) {

    public UpdateProfileRequest {
        email = email == null ? null : email.trim().toLowerCase(Locale.ROOT);
    }
}
