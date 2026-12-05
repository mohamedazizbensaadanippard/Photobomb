package com.photobomb;

import com.fasterxml.jackson.databind.JsonNode;
import com.photobomb.service.FileStorageService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;

import java.nio.file.Files;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class PhotoApiTest extends ApiTestBase {

    @Autowired
    private FileStorageService stockage;

    @Test
    void uploadPuisListePaginee() throws Exception {
        String bearer = bearer(inscrire(emailUnique(), "motdepasse1"));
        JsonNode photo = uploader(bearer, "Vacances à Bizerte");
        assertTrue(photo.get("nomFichier").asText().endsWith(".png"));

        mvc.perform(get("/api/photos").header("Authorization", bearer))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].id").value(photo.get("id").asLong()))
                .andExpect(jsonPath("$.content[0].description").value("Vacances à Bizerte"))
                .andExpect(jsonPath("$.page").value(0))
                .andExpect(jsonPath("$.size").value(24))
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.totalPages").value(1));

        mvc.perform(get("/api/photos/search?mot=bizerte").header("Authorization", bearer))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));
    }

    @Test
    void listeNeContientQueSesPhotos() throws Exception {
        String a = bearer(inscrire(emailUnique(), "motdepasse1"));
        String b = bearer(inscrire(emailUnique(), "motdepasse1"));
        uploader(a, "a");
        mvc.perform(get("/api/photos").header("Authorization", b))
                .andExpect(jsonPath("$.totalElements").value(0));
    }

    @Test
    void autreUtilisateurNePeutNiLireNiModifierNiSupprimer() throws Exception {
        String a = bearer(inscrire(emailUnique(), "motdepasse1"));
        String b = bearer(inscrire(emailUnique(), "motdepasse1"));
        long id = uploader(a, "privee").get("id").asLong();

        mvc.perform(get("/api/photos/" + id).header("Authorization", b))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.message").value("Accès refusé"));
        mvc.perform(put("/api/photos/" + id).header("Authorization", b)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("description", "piratee", "motsCles", ""))))
                .andExpect(status().isForbidden());
        mvc.perform(delete("/api/photos/" + id).header("Authorization", b))
                .andExpect(status().isForbidden());

        // la photo est intacte
        mvc.perform(get("/api/photos/" + id).header("Authorization", a))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.description").value("privee"));
    }

    @Test
    void proprietaireModifieEtSupprime() throws Exception {
        String a = bearer(inscrire(emailUnique(), "motdepasse1"));
        JsonNode photo = uploader(a, "avant");
        long id = photo.get("id").asLong();
        var fichier = stockage.getDossier().resolve(photo.get("nomFichier").asText());
        assertTrue(Files.exists(fichier));

        mvc.perform(put("/api/photos/" + id).header("Authorization", a)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("description", "après", "motsCles", "plage"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.description").value("après"));

        mvc.perform(delete("/api/photos/" + id).header("Authorization", a))
                .andExpect(status().isNoContent());
        assertFalse(Files.exists(fichier));
        mvc.perform(get("/api/photos/" + id).header("Authorization", a))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Photo introuvable"));
    }

    @Test
    void descriptionTropLongue() throws Exception {
        String a = bearer(inscrire(emailUnique(), "motdepasse1"));
        long id = uploader(a, "x").get("id").asLong();
        mvc.perform(put("/api/photos/" + id).header("Authorization", a)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("description", "x".repeat(256)))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("La description ne doit pas dépasser 255 caractères"));
    }

    @Test
    void albumSupprimeParUnAutreUtilisateur() throws Exception {
        String a = bearer(inscrire(emailUnique(), "motdepasse1"));
        String b = bearer(inscrire(emailUnique(), "motdepasse1"));
        JsonNode album = corps(mvc.perform(post("/api/albums").header("Authorization", a)
                        .contentType(MediaType.APPLICATION_JSON).content(json(Map.of("nom", "Vacances"))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.nom").value("Vacances")).andReturn());
        long id = album.get("id").asLong();

        mvc.perform(delete("/api/albums/" + id).header("Authorization", b))
                .andExpect(status().isForbidden());
        mvc.perform(delete("/api/albums/" + id).header("Authorization", a))
                .andExpect(status().isNoContent());
    }
}
