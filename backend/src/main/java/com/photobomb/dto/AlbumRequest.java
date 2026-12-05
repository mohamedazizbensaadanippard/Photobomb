package com.photobomb.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// Corps de POST /api/albums
public record AlbumRequest(
        @NotBlank(message = "Le nom de l'album est obligatoire")
        @Size(max = 100, message = "Le nom de l'album ne doit pas dépasser 100 caractères")
        String nom) {
}
