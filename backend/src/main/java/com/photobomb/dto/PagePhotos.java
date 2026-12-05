package com.photobomb.dto;

import com.photobomb.model.Photo;
import org.springframework.data.domain.Page;

import java.util.List;

public record PagePhotos(List<PhotoDto> content, int page, int size, long totalElements, int totalPages) {

    public static PagePhotos de(Page<Photo> p) {
        return new PagePhotos(p.getContent().stream().map(PhotoDto::de).toList(),
                p.getNumber(), p.getSize(), p.getTotalElements(), p.getTotalPages());
    }
}
