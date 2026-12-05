package com.photobomb.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

// S'occupe uniquement des fichiers sur le disque (enregistrer / supprimer).
@Service
public class FileStorageService {

    private static final Set<String> EXTENSIONS = Set.of("jpg", "jpeg", "png", "gif", "webp");

    private final Path dossier;

    public FileStorageService(@Value("${app.upload-dir:uploads}") String dossierUpload) throws IOException {
        this.dossier = Path.of(dossierUpload).toAbsolutePath().normalize();
        Files.createDirectories(this.dossier);
    }

    public Path getDossier() {
        return dossier;
    }

    // Enregistre l'image sous un nom unique (UUID) et renvoie ce nom.
    // Le nom d'origine n'est jamais utilise : ca evite les collisions et les noms dangereux.
    public String enregistrer(MultipartFile fichier) {
        if (fichier == null || fichier.isEmpty()) {
            throw new IllegalArgumentException("Aucun fichier reçu");
        }
        String type = fichier.getContentType();
        if (type == null || !type.startsWith("image/")) {
            throw new IllegalArgumentException("Le fichier doit être une image");
        }
        String extension = extension(fichier.getOriginalFilename());
        if (!EXTENSIONS.contains(extension)) {
            throw new IllegalArgumentException("Format non supporté (jpg, png, gif ou webp)");
        }

        String nom = UUID.randomUUID() + "." + extension;
        try (InputStream in = fichier.getInputStream()) {
            Files.copy(in, dossier.resolve(nom));
        } catch (IOException e) {
            throw new IllegalStateException("Impossible d'enregistrer le fichier", e);
        }
        return nom;
    }

    public void supprimer(String nom) {
        if (nom == null || nom.isBlank()) return;
        Path chemin = dossier.resolve(nom).normalize();
        if (!chemin.startsWith(dossier)) return; // securite : jamais en dehors du dossier
        try {
            Files.deleteIfExists(chemin);
        } catch (IOException ignored) {
            // le fichier restera sur le disque, ce n'est pas bloquant
        }
    }

    private String extension(String nom) {
        if (nom == null || !nom.contains(".")) return "";
        return nom.substring(nom.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
    }
}
