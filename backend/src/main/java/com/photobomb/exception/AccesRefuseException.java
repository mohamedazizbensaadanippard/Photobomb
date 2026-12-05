package com.photobomb.exception;

// 403 : la ressource appartient a un autre utilisateur
public class AccesRefuseException extends RuntimeException {
    public AccesRefuseException() {
        super("Accès refusé");
    }
}
