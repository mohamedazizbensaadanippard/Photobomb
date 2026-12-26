package com.photobomb.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import java.time.LocalDateTime;

// Sprint 3 : un commentaire ecrit par un utilisateur sur une photo
@Entity
@Table(name = "commentaires")
public class Commentaire {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(length = 500)
    private String texte;

    private LocalDateTime dateCommentaire = LocalDateTime.now();

    // qui a ecrit le commentaire
    @ManyToOne
    @JoinColumn(name = "auteur_id")
    private User auteur;

    // sur quelle photo (pas renvoye en JSON : on sait deja de quelle photo il s'agit)
    @JsonIgnore
    @ManyToOne
    @JoinColumn(name = "photo_id")
    private Photo photo;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTexte() { return texte; }
    public void setTexte(String texte) { this.texte = texte; }

    public LocalDateTime getDateCommentaire() { return dateCommentaire; }
    public void setDateCommentaire(LocalDateTime dateCommentaire) { this.dateCommentaire = dateCommentaire; }

    public User getAuteur() { return auteur; }
    public void setAuteur(User auteur) { this.auteur = auteur; }

    public Photo getPhoto() { return photo; }
    public void setPhoto(Photo photo) { this.photo = photo; }
}
