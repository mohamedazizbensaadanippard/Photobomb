package com.photobomb.exception;

// 409 : email deja pris par un autre compte
public class EmailDejaUtiliseException extends RuntimeException {
    public EmailDejaUtiliseException() {
        super("Cet email est déjà utilisé");
    }
}
