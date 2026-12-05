package com.photobomb;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.Base64;
import java.util.Map;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

// Outils communs aux tests d'API
abstract class ApiTestBase {

    // petit PNG 1x1 valide
    static final byte[] PNG = Base64.getDecoder().decode(
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==");

    @Autowired
    protected MockMvc mvc;

    @Autowired
    protected ObjectMapper mapper;

    protected String json(Object o) throws Exception {
        return mapper.writeValueAsString(o);
    }

    protected JsonNode corps(MvcResult r) throws Exception {
        return mapper.readTree(r.getResponse().getContentAsString(java.nio.charset.StandardCharsets.UTF_8));
    }

    protected String emailUnique() {
        return "u" + UUID.randomUUID().toString().substring(0, 8) + "@mail.com";
    }

    // Inscrit un utilisateur et renvoie la reponse { token, user }
    protected JsonNode inscrire(String email, String motDePasse) throws Exception {
        MvcResult r = mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                        .content(json(Map.of("nom", "Test", "alias", "test", "email", email, "motDePasse", motDePasse))))
                .andExpect(status().isCreated()).andReturn();
        return corps(r);
    }

    protected String bearer(JsonNode auth) {
        return "Bearer " + auth.get("token").asText();
    }

    // Upload d'un PNG et renvoie le PhotoDto
    protected JsonNode uploader(String bearer, String description) throws Exception {
        MockMultipartFile fichier = new MockMultipartFile("fichier", "photo.png", "image/png", PNG);
        MvcResult r = mvc.perform(multipart("/api/photos").file(fichier)
                        .param("description", description)
                        .header("Authorization", bearer))
                .andExpect(status().isCreated()).andReturn();
        return corps(r);
    }
}
