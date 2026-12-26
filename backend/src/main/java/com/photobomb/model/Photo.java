package com.photobomb.model;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "photos")
public class Photo {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // nom du fichier sur le serveur (dossier uploads)
    private String nomFichier;

    private String description;
    private String motsCles;

    private LocalDate datePriseDeVue;
    private LocalDateTime dateUpload = LocalDateTime.now();

    // Metadonnees du fichier, remplies a l'upload (Sprint 2 : recherche par metadonnees)
    private String format;  // jpg, png, gif...
    private Long taille;    // taille du fichier en octets

    @ManyToOne
    @JoinColumn(name = "proprietaire_id")
    private User proprietaire;

    // une photo peut ne pas etre dans un album
    @ManyToOne
    @JoinColumn(name = "album_id")
    private Album album;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getNomFichier() { return nomFichier; }
    public void setNomFichier(String nomFichier) { this.nomFichier = nomFichier; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getMotsCles() { return motsCles; }
    public void setMotsCles(String motsCles) { this.motsCles = motsCles; }

    public LocalDate getDatePriseDeVue() { return datePriseDeVue; }
    public void setDatePriseDeVue(LocalDate datePriseDeVue) { this.datePriseDeVue = datePriseDeVue; }

    public LocalDateTime getDateUpload() { return dateUpload; }
    public void setDateUpload(LocalDateTime dateUpload) { this.dateUpload = dateUpload; }

    public String getFormat() { return format; }
    public void setFormat(String format) { this.format = format; }

    public Long getTaille() { return taille; }
    public void setTaille(Long taille) { this.taille = taille; }

    public User getProprietaire() { return proprietaire; }
    public void setProprietaire(User proprietaire) { this.proprietaire = proprietaire; }

    public Album getAlbum() { return album; }
    public void setAlbum(Album album) { this.album = album; }
}
