package com.photobomb.dto;

import jakarta.validation.constraints.Size;

// Corps de PUT /api/photos/{id}
public record PhotoUpdateRequest(
        @Size(max = 255, message = "La description ne doit pas dépasser 255 caractères")
        String description,

        @Size(max = 255, message = "Les mots-clés ne doivent pas dépasser 255 caractères")
        String motsCles) {
}
