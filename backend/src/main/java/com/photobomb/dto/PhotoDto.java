package com.photobomb.dto;

import com.photobomb.model.Photo;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record PhotoDto(Long id, String nomFichier, String description, String motsCles,
                       LocalDate datePriseDeVue, LocalDateTime dateUpload, Long albumId) {

    public static PhotoDto de(Photo p) {
        return new PhotoDto(p.getId(), p.getNomFichier(), p.getDescription(), p.getMotsCles(),
                p.getDatePriseDeVue(), p.getDateUpload(),
                p.getAlbum() == null ? null : p.getAlbum().getId());
    }
}
