package com.photobomb.dto;

import com.photobomb.model.Album;

public record AlbumDto(Long id, String nom) {

    public static AlbumDto de(Album a) {
        return new AlbumDto(a.getId(), a.getNom());
    }
}
