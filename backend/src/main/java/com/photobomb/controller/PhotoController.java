package com.photobomb.controller;

import com.photobomb.dto.PagePhotos;
import com.photobomb.dto.PhotoDto;
import com.photobomb.dto.PhotoUpdateRequest;
import com.photobomb.model.User;
import com.photobomb.service.PhotoService;
import jakarta.validation.Valid;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.time.LocalDate;

// L'utilisateur vient toujours du token (@AuthenticationPrincipal), jamais de l'URL.
@RestController
@RequestMapping("/api/photos")
public class PhotoController {

    private final PhotoService photoService;

    public PhotoController(PhotoService photoService) {
        this.photoService = photoService;
    }

    // GET /api/photos?page=0&size=24
    @GetMapping
    public PagePhotos lister(@AuthenticationPrincipal User user,
                             @RequestParam(defaultValue = "0") int page,
                             @RequestParam(defaultValue = "24") int size) {
        return PagePhotos.de(photoService.lister(user, page, size));
    }

    // GET /api/photos/search?mot=plage&page=0&size=24
    @GetMapping("/search")
    public PagePhotos chercher(@AuthenticationPrincipal User user,
                               @RequestParam String mot,
                               @RequestParam(defaultValue = "0") int page,
                               @RequestParam(defaultValue = "24") int size) {
        return PagePhotos.de(photoService.chercher(user, mot, page, size));
    }

    // GET /api/photos/5
    @GetMapping("/{id}")
    public PhotoDto trouver(@AuthenticationPrincipal User user, @PathVariable Long id) {
        return PhotoDto.de(photoService.trouver(id, user));
    }

    // PUT /api/photos/5   body : { "description": "...", "motsCles": "..." }
    @PutMapping("/{id}")
    public PhotoDto modifier(@AuthenticationPrincipal User user, @PathVariable Long id,
                             @Valid @RequestBody PhotoUpdateRequest req) {
        return PhotoDto.de(photoService.modifier(id, user, req.description(), req.motsCles()));
    }

    // DELETE /api/photos/5
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(@AuthenticationPrincipal User user, @PathVariable Long id) {
        photoService.supprimer(id, user);
        return ResponseEntity.noContent().build();
    }

    // POST /api/photos   (multipart/form-data)
    //   fichier        : l'image (obligatoire)
    //   description    : texte (optionnel, 255 max)
    //   motsCles       : "plage, ete" (optionnel, 255 max)
    //   datePriseDeVue : 2026-08-15 (optionnel)
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<PhotoDto> uploader(
            @AuthenticationPrincipal User user,
            @RequestParam("fichier") MultipartFile fichier,
            @RequestParam(required = false) String description,
            @RequestParam(required = false) String motsCles,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate datePriseDeVue) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(PhotoDto.de(photoService.uploader(user, fichier, description, motsCles, datePriseDeVue)));
    }
}
