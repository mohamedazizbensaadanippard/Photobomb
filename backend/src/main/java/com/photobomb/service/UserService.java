package com.photobomb.service;

import com.photobomb.model.User;
import com.photobomb.repository.UserRepository;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Optional;
import java.util.UUID;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    // Inscription : on verifie les champs puis on hache le mot de passe
    public User inscrire(User user) {
        if (user.getEmail() == null || user.getEmail().isBlank()) {
            throw new IllegalArgumentException("L'email est obligatoire");
        }
        if (user.getMotDePasse() == null || user.getMotDePasse().length() < 8) {
            throw new IllegalArgumentException("Le mot de passe doit contenir au moins 8 caracteres");
        }
        if (userRepository.existsByEmail(user.getEmail())) {
            throw new IllegalArgumentException("Cet email est deja utilise");
        }
        user.setMotDePasse(encoder.encode(user.getMotDePasse()));
        user.setRole("USER");
        return userRepository.save(user);
    }

    public Optional<User> trouver(Long id) {
        return userRepository.findById(id);
    }

    // Modifier le profil : nom, alias, email, bio
    public User modifierProfil(Long id, String nom, String alias, String email, String bio) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable"));
        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException("L'email est obligatoire");
        }
        // si l'email change, il ne doit pas deja etre utilise par quelqu'un d'autre
        if (!email.equals(user.getEmail()) && userRepository.existsByEmail(email)) {
            throw new IllegalArgumentException("Cet email est deja utilise");
        }
        user.setNom(nom);
        user.setAlias(alias);
        user.setEmail(email.trim());
        user.setBio(bio);
        return userRepository.save(user);
    }

    // Changer le mot de passe : il faut donner l'ancien
    public void changerMotDePasse(Long id, String ancien, String nouveau) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable"));
        if (ancien == null || !encoder.matches(ancien, user.getMotDePasse())) {
            throw new IllegalArgumentException("L'ancien mot de passe est incorrect");
        }
        if (nouveau == null || nouveau.length() < 8) {
            throw new IllegalArgumentException("Le mot de passe doit contenir au moins 8 caracteres");
        }
        user.setMotDePasse(encoder.encode(nouveau));
        userRepository.save(user);
    }

    // Photo de profil : l'image est copiee dans uploads/ avec un nom unique
    public User changerPhoto(Long id, MultipartFile fichier) throws IOException {
        if (fichier == null || fichier.isEmpty()) {
            throw new IllegalArgumentException("Aucun fichier recu");
        }
        String type = fichier.getContentType();
        if (type == null || !type.startsWith("image/")) {
            throw new IllegalArgumentException("Le fichier doit etre une image");
        }
        User user = userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable"));

        String original = fichier.getOriginalFilename() == null ? "" : fichier.getOriginalFilename();
        int point = original.lastIndexOf('.');
        String extension = point >= 0 ? original.substring(point).toLowerCase() : "";
        String nomFichier = "profil-" + UUID.randomUUID() + extension;

        Path dossier = Paths.get("uploads");
        Files.createDirectories(dossier);
        Files.copy(fichier.getInputStream(), dossier.resolve(nomFichier), StandardCopyOption.REPLACE_EXISTING);

        user.setPhotoProfil(nomFichier);
        return userRepository.save(user);
    }

    // Connexion : renvoie l'utilisateur, ou null si email / mot de passe faux
    public User connecter(String email, String motDePasse) {
        if (email == null || motDePasse == null) {
            return null;
        }
        return userRepository.findByEmail(email)
                .filter(u -> encoder.matches(motDePasse, u.getMotDePasse()))
                .orElse(null);
    }
}
