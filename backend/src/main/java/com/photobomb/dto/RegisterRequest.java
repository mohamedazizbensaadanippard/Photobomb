package com.photobomb.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.Locale;

// Corps de POST /api/auth/register. Les autres champs envoyes (id, role...) sont ignores.
public record RegisterRequest(
        @NotBlank(message = "Le nom est obligatoire")
        @Size(max = 100, message = "Le nom ne doit pas dépasser 100 caractères")
        String nom,

        @NotBlank(message = "L'alias est obligatoire")
        @Size(max = 50, message = "L'alias ne doit pas dépasser 50 caractères")
        String alias,

        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "L'email n'est pas valide")
        String email,

        @NotNull(message = "Le mot de passe doit contenir au moins 8 caractères")
        @Size(min = 8, message = "Le mot de passe doit contenir au moins 8 caractères")
        String motDePasse) {

    // email sans espaces et en minuscules
    public RegisterRequest {
        email = email == null ? null : email.trim().toLowerCase(Locale.ROOT);
    }
}
