package com.photobomb.service;

import com.photobomb.dto.*;
import com.photobomb.exception.EmailDejaUtiliseException;
import com.photobomb.exception.IdentifiantsIncorrectsException;
import com.photobomb.exception.RessourceIntrouvableException;
import com.photobomb.model.User;
import com.photobomb.repository.UserRepository;
import com.photobomb.security.JwtService;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final FileStorageService stockage;
    private final PasswordEncoder encoder;
    private final JwtService jwtService;

    public UserService(UserRepository userRepository, FileStorageService stockage,
                       PasswordEncoder encoder, JwtService jwtService) {
        this.userRepository = userRepository;
        this.stockage = stockage;
        this.encoder = encoder;
        this.jwtService = jwtService;
    }

    // Utilisateur + token JWT, renvoye apres inscription, connexion et modification du profil
    public AuthResponse reponseAuth(User user) {
        return new AuthResponse(jwtService.generer(user.getId()), UserDto.de(user));
    }

    // Inscription : on cree TOUJOURS un nouvel utilisateur a partir des seuls champs du DTO
    public AuthResponse inscrire(RegisterRequest req) {
        if (userRepository.existsByEmail(req.email())) {
            throw new EmailDejaUtiliseException();
        }
        User user = new User();
        user.setNom(req.nom().trim());
        user.setAlias(req.alias().trim());
        user.setEmail(req.email());
        user.setMotDePasse(encoder.encode(req.motDePasse()));
        user.setRole("USER");
        try {
            user = userRepository.saveAndFlush(user);
        } catch (DataIntegrityViolationException e) {
            throw new EmailDejaUtiliseException(); // deux inscriptions simultanees avec le meme email
        }
        return reponseAuth(user);
    }

    // Connexion : meme message que l'email soit inconnu ou le mot de passe faux
    public AuthResponse connecter(LoginRequest req) {
        User user = userRepository.findByEmail(req.email())
                .filter(u -> encoder.matches(req.motDePasse(), u.getMotDePasse()))
                .orElseThrow(IdentifiantsIncorrectsException::new);
        return reponseAuth(user);
    }

    public AuthResponse modifierProfil(Long userId, UpdateProfileRequest req) {
        User user = charger(userId);
        userRepository.findByEmail(req.email())
                .filter(autre -> !autre.getId().equals(userId))
                .ifPresent(autre -> { throw new EmailDejaUtiliseException(); });
        user.setNom(req.nom().trim());
        user.setAlias(req.alias().trim());
        user.setEmail(req.email());
        try {
            user = userRepository.saveAndFlush(user);
        } catch (DataIntegrityViolationException e) {
            throw new EmailDejaUtiliseException();
        }
        return reponseAuth(user);
    }

    public void changerMotDePasse(Long userId, ChangePasswordRequest req) {
        User user = charger(userId);
        if (!encoder.matches(req.ancienMotDePasse(), user.getMotDePasse())) {
            throw new IllegalArgumentException("L'ancien mot de passe est incorrect");
        }
        user.setMotDePasse(encoder.encode(req.nouveauMotDePasse()));
        userRepository.save(user);
    }

    // La photo est gardee dans uploads/ ; PostgreSQL ne stocke que son nom genere.
    public User changerPhotoProfil(Long userId, MultipartFile fichier) {
        User user = charger(userId);

        String nouveauNom = stockage.enregistrer(fichier);
        String ancienNom = user.getPhotoProfil();
        user.setPhotoProfil(nouveauNom);

        try {
            User enregistre = userRepository.save(user);
            stockage.supprimer(ancienNom);
            return enregistre;
        } catch (RuntimeException e) {
            stockage.supprimer(nouveauNom);
            throw e;
        }
    }

    private User charger(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new RessourceIntrouvableException("Utilisateur introuvable"));
    }
}
