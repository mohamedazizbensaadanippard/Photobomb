package com.photobomb.model;

import jakarta.persistence.*;

@Entity
@Table(name = "albums")
public class Album {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String nom;

    @ManyToOne
    @JoinColumn(name = "proprietaire_id")
    private User proprietaire;

    // Sprint 3 : les utilisateurs avec qui l'album est partage (ils le voient en lecture seule).
    // Une table album_partages (album_id, user_id) est creee automatiquement.
    @ManyToMany(fetch = FetchType.EAGER)
    @JoinTable(name = "album_partages",
               joinColumns = @JoinColumn(name = "album_id"),
               inverseJoinColumns = @JoinColumn(name = "user_id"))
    private java.util.List<User> partageAvec = new java.util.ArrayList<>();

    // Couverture choisie par l'utilisateur (fichier dans uploads/). null = couverture automatique
    private String couvertureFichier;

    // Ces deux champs ne sont pas dans la base (@Transient) :
    // le service les calcule a chaque fois qu'on liste les albums.
    @Transient
    private int photoCount;

    // nom du fichier de la photo la plus recente de l'album (null si l'album est vide)
    @Transient
    private String couverture;

    // noms de fichiers de quelques photos de l'album (pour la pellicule sur la carte)
    @Transient
    private java.util.List<String> apercu = new java.util.ArrayList<>();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public User getProprietaire() { return proprietaire; }
    public void setProprietaire(User proprietaire) { this.proprietaire = proprietaire; }

    public int getPhotoCount() { return photoCount; }
    public void setPhotoCount(int photoCount) { this.photoCount = photoCount; }

    public String getCouverture() { return couverture; }
    public void setCouverture(String couverture) { this.couverture = couverture; }

    public String getCouvertureFichier() { return couvertureFichier; }
    public void setCouvertureFichier(String couvertureFichier) { this.couvertureFichier = couvertureFichier; }

    // true si la couverture a ete choisie (et pas prise de la derniere photo)
    public boolean isCouverturePerso() { return couvertureFichier != null; }

    public java.util.List<String> getApercu() { return apercu; }
    public void setApercu(java.util.List<String> apercu) { this.apercu = apercu; }

    public java.util.List<User> getPartageAvec() { return partageAvec; }
    public void setPartageAvec(java.util.List<User> partageAvec) { this.partageAvec = partageAvec; }
}
