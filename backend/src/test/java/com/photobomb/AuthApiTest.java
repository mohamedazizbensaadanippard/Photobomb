package com.photobomb;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AuthApiTest extends ApiTestBase {

    private org.springframework.test.web.servlet.ResultActions register(Map<String, Object> body) throws Exception {
        return mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(json(body)));
    }

    @Test
    void inscriptionRenvoieUnToken() throws Exception {
        String email = "  " + emailUnique().toUpperCase() + " ";
        register(Map.of("nom", "Alice", "alias", "alice", "email", email, "motDePasse", "motdepasse1"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andExpect(jsonPath("$.user.email").value(email.trim().toLowerCase()))
                .andExpect(jsonPath("$.user.role").value("USER"))
                .andExpect(jsonPath("$.user.motDePasse").doesNotExist());
    }

    @Test
    void emailDejaUtilise() throws Exception {
        String email = emailUnique();
        inscrire(email, "motdepasse1");
        register(Map.of("nom", "B", "alias", "b", "email", email.toUpperCase(), "motDePasse", "motdepasse1"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cet email est déjà utilisé"));
    }

    @Test
    void motDePasseTropCourt() throws Exception {
        register(Map.of("nom", "B", "alias", "b", "email", emailUnique(), "motDePasse", "court"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le mot de passe doit contenir au moins 8 caractères"));
    }

    @Test
    void emailInvalide() throws Exception {
        register(Map.of("nom", "B", "alias", "b", "email", "pas-un-email", "motDePasse", "motdepasse1"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("L'email n'est pas valide"));
    }

    @Test
    void inscriptionAvecIdExistantCreeUnNouvelUtilisateur() throws Exception {
        String emailA = emailUnique();
        JsonNode a = inscrire(emailA, "motdepasse1");
        long idA = a.get("user").get("id").asLong();

        String emailB = emailUnique();
        JsonNode b = corps(register(Map.of("id", idA, "role", "ADMIN", "nom", "Pirate", "alias", "pirate",
                "email", emailB, "motDePasse", "autremdp123"))
                .andExpect(status().isCreated()).andReturn());
        assertNotEquals(idA, b.get("user").get("id").asLong());
        assertEquals("USER", b.get("user").get("role").asText());

        // le compte existant est inchange et son mot de passe aussi
        mvc.perform(get("/api/users/me").header("Authorization", bearer(a)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nom").value("Test"))
                .andExpect(jsonPath("$.email").value(emailA));
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("email", emailA, "motDePasse", "motdepasse1"))))
                .andExpect(status().isOk());
    }

    @Test
    void connexionReussie() throws Exception {
        String email = emailUnique();
        inscrire(email, "motdepasse1");
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("email", email, "motDePasse", "motdepasse1"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andExpect(jsonPath("$.user.email").value(email));
    }

    @Test
    void connexionMauvaisMotDePasse() throws Exception {
        String email = emailUnique();
        inscrire(email, "motdepasse1");
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("email", email, "motDePasse", "mauvais-mdp"))))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("Email ou mot de passe incorrect"));
    }

    @Test
    void routeProtegeeSansToken() throws Exception {
        String reponse = mvc.perform(get("/api/photos"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("Session expirée, veuillez vous reconnecter"))
                .andReturn().getResponse().getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        assertFalse(reponse.isEmpty());
    }

    @Test
    void tokenInvalide() throws Exception {
        mvc.perform(get("/api/photos").header("Authorization", "Bearer n-importe-quoi"))
                .andExpect(status().isUnauthorized());
    }
}
