package com.photobomb.repository;

import com.photobomb.model.Photo;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface PhotoRepository extends JpaRepository<Photo, Long> {

    // plus recentes d'abord (l'id departage deux photos du meme instant)
    Page<Photo> findByProprietaireIdOrderByDateUploadDescIdDesc(Long userId, Pageable pageable);

    List<Photo> findByAlbumId(Long albumId);

    // recherche simple dans la description (sans tenir compte des majuscules)
    Page<Photo> findByProprietaireIdAndDescriptionContainingIgnoreCaseOrderByDateUploadDescIdDesc(
            Long userId, String mot, Pageable pageable);
}
