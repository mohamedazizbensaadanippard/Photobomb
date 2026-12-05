package com.photobomb.service;

import com.photobomb.exception.AccesRefuseException;
import com.photobomb.exception.RessourceIntrouvableException;
import com.photobomb.model.Album;
import com.photobomb.model.Photo;
import com.photobomb.model.User;
import com.photobomb.repository.AlbumRepository;
import com.photobomb.repository.PhotoRepository;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class AlbumService {

    private final AlbumRepository albumRepository;
    private final PhotoRepository photoRepository;

    public AlbumService(AlbumRepository albumRepository, PhotoRepository photoRepository) {
        this.albumRepository = albumRepository;
        this.photoRepository = photoRepository;
    }

    public List<Album> lister(User user) {
        return albumRepository.findByProprietaireId(user.getId());
    }

    public Album creer(String nom, User user) {
        Album album = new Album();
        album.setNom(nom.trim());
        album.setProprietaire(user);
        return albumRepository.save(album);
    }

    public void supprimer(Long id, User user) {
        Album album = albumRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException("Album introuvable"));
        if (album.getProprietaire() == null || !album.getProprietaire().getId().equals(user.getId())) {
            throw new AccesRefuseException();
        }
        // on garde les photos : elles n'ont simplement plus d'album
        for (Photo p : photoRepository.findByAlbumId(id)) {
            p.setAlbum(null);
            photoRepository.save(p);
        }
        albumRepository.delete(album);
    }
}
