package com.photobomb.controller;

import com.photobomb.dto.AuthResponse;
import com.photobomb.dto.LoginRequest;
import com.photobomb.dto.RegisterRequest;
import com.photobomb.service.UserService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

// Routes publiques. Les erreurs sont gerees par GlobalExceptionHandler.
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserService userService;

    public AuthController(UserService userService) {
        this.userService = userService;
    }

    // POST /api/auth/register   body : { nom, alias, email, motDePasse }
    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody RegisterRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(userService.inscrire(req));
    }

    // POST /api/auth/login   body : { email, motDePasse }
    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest req) {
        return userService.connecter(req);
    }
}
