package com.photobomb.exception;

// 404 : la ressource n'existe pas
public class RessourceIntrouvableException extends RuntimeException {
    public RessourceIntrouvableException(String message) {
        super(message);
    }
}
