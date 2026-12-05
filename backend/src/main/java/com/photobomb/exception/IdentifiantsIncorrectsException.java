package com.photobomb.exception;

// 401 : mauvais email / mot de passe a la connexion
public class IdentifiantsIncorrectsException extends RuntimeException {
    public IdentifiantsIncorrectsException() {
        super("Email ou mot de passe incorrect");
    }
}
