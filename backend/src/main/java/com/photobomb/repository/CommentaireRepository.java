package com.photobomb.repository;

import com.photobomb.model.Commentaire;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface CommentaireRepository extends JpaRepository<Commentaire, Long> {

    // les commentaires d'une photo, du plus ancien au plus recent
    List<Commentaire> findByPhotoIdOrderByDateCommentaireAsc(Long photoId);
}
