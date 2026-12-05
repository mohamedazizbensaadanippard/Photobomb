package com.photobomb.dto;

import jakarta.validation.constraints.NotBlank;

import java.util.Locale;

// Corps de POST /api/auth/login
public record LoginRequest(
        @NotBlank(message = "L'email est obligatoire")
        String email,

        @NotBlank(message = "Le mot de passe est obligatoire")
        String motDePasse) {

    public LoginRequest {
        email = email == null ? null : email.trim().toLowerCase(Locale.ROOT);
    }
}
