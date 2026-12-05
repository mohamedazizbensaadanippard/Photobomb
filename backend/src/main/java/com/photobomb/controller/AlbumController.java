package com.photobomb.controller;

import com.photobomb.dto.AlbumDto;
import com.photobomb.dto.AlbumRequest;
import com.photobomb.model.User;
import com.photobomb.service.AlbumService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/albums")
public class AlbumController {

    private final AlbumService albumService;

    public AlbumController(AlbumService albumService) {
        this.albumService = albumService;
    }

    // GET /api/albums
    @GetMapping
    public List<AlbumDto> lister(@AuthenticationPrincipal User user) {
        return albumService.lister(user).stream().map(AlbumDto::de).toList();
    }

    // POST /api/albums   body : { "nom": "Vacances" }
    @PostMapping
    public ResponseEntity<AlbumDto> creer(@AuthenticationPrincipal User user, @Valid @RequestBody AlbumRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(AlbumDto.de(albumService.creer(req.nom(), user)));
    }

    // DELETE /api/albums/3
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> supprimer(@AuthenticationPrincipal User user, @PathVariable Long id) {
        albumService.supprimer(id, user);
        return ResponseEntity.noContent().build();
    }
}
