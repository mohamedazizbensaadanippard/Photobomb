package com.photobomb.repository;

import com.photobomb.model.Album;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface AlbumRepository extends JpaRepository<Album, Long> {

    List<Album> findByProprietaireId(Long userId);

    // Sprint 3 : les albums partages avec cet utilisateur
    List<Album> findByPartageAvecId(Long userId);
}
