package com.photobomb.controller;

import com.photobomb.model.Photo;
import com.photobomb.service.PhotoService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;
import java.time.LocalDate;

// Pour l'instant on passe userId dans l'URL.
// Sprint 2 : toutes ces routes exigent le header Authorization: Bearer <token> (voir JwtInterceptor).
@RestController
@RequestMapping("/api/photos")
public class PhotoController {

    private final PhotoService photoService;

    public PhotoController(PhotoService photoService) {
        this.photoService = photoService;
    }

    // GET /api/photos?userId=1
    @GetMapping
    public List<Photo> lister(@RequestParam Long userId) {
        return photoService.lister(userId);
    }

    // GET /api/photos/search?userId=1&mot=plage   (description + mots-cles)
    @GetMapping("/search")
    public List<Photo> chercher(@RequestParam Long userId, @RequestParam String mot) {
        return photoService.chercher(userId, mot);
    }

    // GET /api/photos/metadonnees?userId=1&dateDebut=2026-12-01&dateFin=2026-12-31&format=jpg
    // dateDebut, dateFin et format sont facultatifs
    @GetMapping("/metadonnees")
    public List<Photo> chercherParMetadonnees(@RequestParam Long userId,
                                              @RequestParam(required = false) String dateDebut,
                                              @RequestParam(required = false) String dateFin,
                                              @RequestParam(required = false) String format) {
        LocalDate debut = null;
        LocalDate fin = null;
        if (dateDebut != null && !dateDebut.isEmpty()) {
            debut = LocalDate.parse(dateDebut);  // format attendu : 2026-12-01
        }
        if (dateFin != null && !dateFin.isEmpty()) {
            fin = LocalDate.parse(dateFin);
        }
        return photoService.chercherParMetadonnees(userId, debut, fin, format);
    }

    // GET /api/photos/5
    @GetMapping("/{id}")
    public ResponseEntity<Photo> trouver(@PathVariable Long id) {
        return photoService.trouver(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // PUT /api/photos/5   body : { "description": "...", "motsCles": "..." }
    @PutMapping("/{id}")
    public ResponseEntity<Photo> modifier(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return photoService.modifier(id, body.get("description"), body.get("motsCles"))
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // PUT /api/photos/5/album   body : { "albumId": 3 }  ou  { "albumId": null } pour l'enlever
    @PutMapping("/{id}/album")
    public ResponseEntity<?> changerAlbum(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        try {
            Object valeur = body.get("albumId");
            Long albumId = valeur == null ? null : Long.valueOf(valeur.toString());
            return photoService.changerAlbum(id, albumId)
                    .<ResponseEntity<?>>map(ResponseEntity::ok)
                    .orElse(ResponseEntity.notFound().build());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    // DELETE /api/photos/5
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        if (photoService.supprimer(id)) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }

    // POST /api/photos?userId=1   (multipart/form-data : file, description, motsCles)
    // POST /api/photos?userId=1&albumId=3   -> la photo est ajoutee directement dans l'album 3
    @PostMapping
    public ResponseEntity<?> uploader(@RequestParam Long userId,
                                      @RequestParam("file") MultipartFile fichier,
                                      @RequestParam(required = false) String description,
                                      @RequestParam(required = false) String motsCles,
                                      @RequestParam(required = false) Long albumId) {
        try {
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(photoService.uploader(userId, fichier, description, motsCles, albumId));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        } catch (IOException e) {
            return ResponseEntity.internalServerError().body(Map.of("message", "Erreur lors de l'enregistrement du fichier"));
        }
    }
}
