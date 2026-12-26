package com.photobomb.model;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;
import java.time.LocalDateTime;

// "users" et pas "user" car "user" est un mot reserve dans PostgreSQL
@Entity
@Table(name = "users")
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String nom;
    private String alias;

    @Column(unique = true, nullable = false)
    private String email;

    // WRITE_ONLY : on peut l'envoyer dans le JSON mais on ne le renvoie jamais
    @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    private String motDePasse;

    // "USER" ou "ADMIN"
    private String role = "USER";

    private LocalDateTime dateInscription = LocalDateTime.now();

    // Profil : petite description et photo de profil (nom du fichier dans uploads/)
    @Column(length = 500)
    private String bio;

    private String photoProfil;

    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }

    public String getPhotoProfil() { return photoProfil; }
    public void setPhotoProfil(String photoProfil) { this.photoProfil = photoProfil; }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getAlias() { return alias; }
    public void setAlias(String alias) { this.alias = alias; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getMotDePasse() { return motDePasse; }
    public void setMotDePasse(String motDePasse) { this.motDePasse = motDePasse; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public LocalDateTime getDateInscription() { return dateInscription; }
    public void setDateInscription(LocalDateTime dateInscription) { this.dateInscription = dateInscription; }
}
