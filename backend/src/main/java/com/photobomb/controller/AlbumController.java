package com.photobomb.controller;

import com.photobomb.model.Album;
import com.photobomb.model.Photo;
import com.photobomb.service.AlbumService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/albums")
public class AlbumController {

    private final AlbumService albumService;

    public AlbumController(AlbumService albumService) {
        this.albumService = albumService;
    }

    // GET /api/albums?userId=1
    // chaque album contient aussi photoCount (nombre de photos) et couverture (nom du fichier)
    @GetMapping
    public List<Album> lister(@RequestParam Long userId) {
        return albumService.lister(userId);
    }

    // POST /api/albums?userId=1   body : { "nom": "Vacances" }
    @PostMapping
    public ResponseEntity<?> creer(@RequestBody Album album, @RequestParam Long userId) {
        try {
            return ResponseEntity.status(HttpStatus.CREATED).body(albumService.creer(album, userId));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // PUT /api/albums/3   body : { "nom": "Nouveau nom" }
    @PutMapping("/{id}")
    public ResponseEntity<?> renommer(@PathVariable Long id, @RequestBody Map<String, String> body) {
        try {
            return albumService.renommer(id, body.get("nom"))
                    .<ResponseEntity<?>>map(ResponseEntity::ok)
                    .orElse(ResponseEntity.notFound().build());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // GET /api/albums/3/photos
    // Sprint 3 : seulement pour le proprietaire ou les personnes avec qui l'album est partage
    @GetMapping("/{id}/photos")
    public ResponseEntity<?> photos(@PathVariable Long id, @RequestAttribute("userId") Long userId) {
        if (!albumService.peutVoir(id, userId)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Vous n'avez pas acces a cet album"));
        }
        return albumService.photosDe(id)
                .<ResponseEntity<?>>map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // ---------- Sprint 3 : partage ----------

    // GET /api/albums/partages   -> les albums partages avec l'utilisateur connecte
    @GetMapping("/partages")
    public List<Album> partagesAvecMoi(@RequestAttribute("userId") Long userId) {
        return albumService.albumsPartagesAvec(userId);
    }

    // GET /api/albums/3   -> un album (nom, proprietaire, personnes avec qui il est partage)
    @GetMapping("/{id}")
    public ResponseEntity<?> trouver(@PathVariable Long id, @RequestAttribute("userId") Long userId) {
        if (!albumService.peutVoir(id, userId)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Vous n'avez pas acces a cet album"));
        }
        return ResponseEntity.ok(albumService.trouver(id));
    }

    // POST /api/albums/3/partager   body : { "email": "ami@mail.com" }
    @PostMapping("/{id}/partager")
    public ResponseEntity<?> partager(@PathVariable Long id, @RequestBody Map<String, String> body,
                                      @RequestAttribute("userId") Long userId) {
        try {
            return ResponseEntity.ok(albumService.partager(id, userId, body.get("email")));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // DELETE /api/albums/3/partager/7   -> l'utilisateur 7 ne voit plus l'album
    @DeleteMapping("/{id}/partager/{inviteId}")
    public ResponseEntity<?> retirerPartage(@PathVariable Long id, @PathVariable Long inviteId,
                                            @RequestAttribute("userId") Long userId) {
        try {
            return ResponseEntity.ok(albumService.retirerPartage(id, userId, inviteId));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // POST /api/albums/3/cover   (multipart/form-data, champ "file")
    @PostMapping("/{id}/cover")
    public ResponseEntity<?> changerCouverture(@PathVariable Long id, @RequestParam("file") MultipartFile fichier) {
        try {
            return albumService.changerCouverture(id, fichier)
                    .<ResponseEntity<?>>map(ResponseEntity::ok)
                    .orElse(ResponseEntity.notFound().build());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        } catch (IOException e) {
            return ResponseEntity.internalServerError().body(Map.of("message", "Erreur lors de l'enregistrement de l'image"));
        }
    }

    // DELETE /api/albums/3/cover   (revenir a la couverture automatique)
    @DeleteMapping("/{id}/cover")
    public ResponseEntity<?> retirerCouverture(@PathVariable Long id) {
        return albumService.retirerCouverture(id)
                .<ResponseEntity<?>>map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // DELETE /api/albums/3
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        if (albumService.supprimer(id)) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }
}
