package com.photobomb.repository;

import com.photobomb.model.Photo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface PhotoRepository extends JpaRepository<Photo, Long> {

    List<Photo> findByProprietaireIdOrderByDateUploadDesc(Long userId);

    List<Photo> findByAlbumId(Long albumId);

    // photos d'un album, les plus recentes d'abord
    List<Photo> findByAlbumIdOrderByDateUploadDesc(Long albumId);

    // recherche simple dans la description (sans tenir compte des majuscules)
    List<Photo> findByProprietaireIdAndDescriptionContainingIgnoreCase(Long userId, String mot);

    // Sprint 2 : recherche dans la description ET dans les mots-cles
    @Query("select p from Photo p where p.proprietaire.id = :userId and ("
            + "lower(p.description) like lower(concat('%', :mot, '%')) or "
            + "lower(p.motsCles) like lower(concat('%', :mot, '%'))) "
            + "order by p.dateUpload desc")
    List<Photo> rechercher(@Param("userId") Long userId, @Param("mot") String mot);
}
