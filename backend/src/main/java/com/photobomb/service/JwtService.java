package com.photobomb.service;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

// Cree et verifie les jetons JWT.
// Un jeton contient l'id de l'utilisateur, une date de fin et une signature.
@Service
public class JwtService {

    private final SecretKey cle;
    private final long dureeMs;

    public JwtService(@Value("${photobomb.jwt.secret}") String secret,
                      @Value("${photobomb.jwt.heures:24}") long heures) {
        this.cle = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.dureeMs = heures * 60 * 60 * 1000;
    }

    public String genererToken(Long userId, String email) {
        Date maintenant = new Date();
        return Jwts.builder()
                .subject(String.valueOf(userId))
                .claim("email", email)
                .issuedAt(maintenant)
                .expiration(new Date(maintenant.getTime() + dureeMs))
                .signWith(cle)
                .compact();
    }

    // Renvoie l'id de l'utilisateur, ou null si le jeton est faux ou expire
    public Long lireUserId(String token) {
        try {
            Claims claims = Jwts.parser()
                    .verifyWith(cle)
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();
            return Long.valueOf(claims.getSubject());
        } catch (JwtException | IllegalArgumentException e) {
            return null;
        }
    }
}
