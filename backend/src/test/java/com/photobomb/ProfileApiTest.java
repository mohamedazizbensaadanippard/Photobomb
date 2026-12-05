package com.photobomb;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;

import java.util.Map;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class ProfileApiTest extends ApiTestBase {

    @Test
    void lireSonProfil() throws Exception {
        String email = emailUnique();
        String bearer = bearer(inscrire(email, "motdepasse1"));
        mvc.perform(get("/api/users/me").header("Authorization", bearer))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value(email))
                .andExpect(jsonPath("$.motDePasse").doesNotExist());
    }

    @Test
    void modifierProfilRenvoieUnTokenValide() throws Exception {
        String bearer = bearer(inscrire(emailUnique(), "motdepasse1"));
        String nouvelEmail = emailUnique();
        JsonNode reponse = corps(mvc.perform(put("/api/users/me").header("Authorization", bearer)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("nom", "Nouveau Nom", "alias", "nouveau", "email", nouvelEmail))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.user.nom").value("Nouveau Nom"))
                .andExpect(jsonPath("$.user.email").value(nouvelEmail))
                .andReturn());

        mvc.perform(get("/api/users/me").header("Authorization", bearer(reponse)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nom").value("Nouveau Nom"));
    }

    @Test
    void modifierProfilAvecEmailDunAutre() throws Exception {
        String emailA = emailUnique();
        inscrire(emailA, "motdepasse1");
        String bearerB = bearer(inscrire(emailUnique(), "motdepasse1"));
        mvc.perform(put("/api/users/me").header("Authorization", bearerB)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("nom", "B", "alias", "b", "email", emailA))))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cet email est déjà utilisé"));
    }

    @Test
    void changementDeMotDePasse() throws Exception {
        String email = emailUnique();
        String bearer = bearer(inscrire(email, "motdepasse1"));

        mvc.perform(put("/api/users/me/mot-de-passe").header("Authorization", bearer)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("ancienMotDePasse", "faux-ancien", "nouveauMotDePasse", "nouveaumdp1"))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("L'ancien mot de passe est incorrect"));

        mvc.perform(put("/api/users/me/mot-de-passe").header("Authorization", bearer)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("ancienMotDePasse", "motdepasse1", "nouveauMotDePasse", "court"))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le mot de passe doit contenir au moins 8 caractères"));

        mvc.perform(put("/api/users/me/mot-de-passe").header("Authorization", bearer)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("ancienMotDePasse", "motdepasse1", "nouveauMotDePasse", "nouveaumdp1"))))
                .andExpect(status().isNoContent());

        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("email", email, "motDePasse", "nouveaumdp1"))))
                .andExpect(status().isOk());
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("email", email, "motDePasse", "motdepasse1"))))
                .andExpect(status().isUnauthorized());
    }
}
