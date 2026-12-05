package com.photobomb.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.Optional;

// Cree et verifie les tokens JWT (HS256). sub = id de l'utilisateur.
@Service
public class JwtService {

    private final SecretKey cle;
    private final long dureeMs;

    public JwtService(@Value("${app.jwt.secret}") String secret,
                      @Value("${app.jwt.expiration-ms:86400000}") long dureeMs) {
        this.cle = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.dureeMs = dureeMs;
    }

    public String generer(Long userId) {
        Date maintenant = new Date();
        return Jwts.builder()
                .subject(String.valueOf(userId))
                .issuedAt(maintenant)
                .expiration(new Date(maintenant.getTime() + dureeMs))
                .signWith(cle, Jwts.SIG.HS256)
                .compact();
    }

    // Renvoie l'id de l'utilisateur si le token est valide, sinon vide
    public Optional<Long> lireUserId(String token) {
        try {
            Claims claims = Jwts.parser().verifyWith(cle).build()
                    .parseSignedClaims(token).getPayload();
            return Optional.of(Long.valueOf(claims.getSubject()));
        } catch (JwtException | IllegalArgumentException e) {
            return Optional.empty();
        }
    }
}
