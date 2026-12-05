package com.photobomb.exception;

import jakarta.servlet.ServletException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.web.multipart.support.MissingServletRequestPartException;

import java.util.Map;

// Toutes les erreurs de l'API ont la meme forme : { "message": "..." }
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    private static ResponseEntity<Map<String, String>> reponse(HttpStatusCode statut, String message) {
        return ResponseEntity.status(statut).body(Map.of("message", message));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, String>> champInvalide(MethodArgumentNotValidException e) {
        String message = e.getBindingResult().getFieldErrors().stream()
                .map(err -> err.getDefaultMessage())
                .findFirst()
                .orElse("Requête invalide");
        return reponse(HttpStatus.BAD_REQUEST, message);
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> requeteIncorrecte(IllegalArgumentException e) {
        return reponse(HttpStatus.BAD_REQUEST, e.getMessage());
    }

    @ExceptionHandler({HttpMessageNotReadableException.class, MethodArgumentTypeMismatchException.class})
    public ResponseEntity<Map<String, String>> corpsIllisible() {
        return reponse(HttpStatus.BAD_REQUEST, "Requête invalide");
    }

    @ExceptionHandler(MissingServletRequestParameterException.class)
    public ResponseEntity<Map<String, String>> parametreManquant(MissingServletRequestParameterException e) {
        return reponse(HttpStatus.BAD_REQUEST, "Paramètre obligatoire manquant : " + e.getParameterName());
    }

    @ExceptionHandler(MissingServletRequestPartException.class)
    public ResponseEntity<Map<String, String>> partieManquante(MissingServletRequestPartException e) {
        return reponse(HttpStatus.BAD_REQUEST, "Champ obligatoire manquant : " + e.getRequestPartName());
    }

    @ExceptionHandler(IdentifiantsIncorrectsException.class)
    public ResponseEntity<Map<String, String>> identifiants(IdentifiantsIncorrectsException e) {
        return reponse(HttpStatus.UNAUTHORIZED, e.getMessage());
    }

    @ExceptionHandler(AccesRefuseException.class)
    public ResponseEntity<Map<String, String>> accesRefuse(AccesRefuseException e) {
        return reponse(HttpStatus.FORBIDDEN, e.getMessage());
    }

    @ExceptionHandler(RessourceIntrouvableException.class)
    public ResponseEntity<Map<String, String>> introuvable(RessourceIntrouvableException e) {
        return reponse(HttpStatus.NOT_FOUND, e.getMessage());
    }

    @ExceptionHandler(EmailDejaUtiliseException.class)
    public ResponseEntity<Map<String, String>> emailPris(EmailDejaUtiliseException e) {
        return reponse(HttpStatus.CONFLICT, e.getMessage());
    }

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<Map<String, String>> tropLourd() {
        return reponse(HttpStatus.PAYLOAD_TOO_LARGE, "Image trop lourde (10 Mo maximum)");
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, String>> inattendue(Exception e) throws Exception {
        // les erreurs de Spring Security sont gerees par SecurityConfig
        if (e instanceof AccessDeniedException || e instanceof AuthenticationException) {
            throw e;
        }
        // erreurs HTTP standard de Spring (404, 405, 415...) : on garde leur code
        if (e instanceof ErrorResponse er && e instanceof ServletException) {
            String message = er.getStatusCode().value() == 404 ? "Ressource introuvable" : "Requête invalide";
            return reponse(er.getStatusCode(), message);
        }
        log.error("Erreur inattendue", e);
        return reponse(HttpStatus.INTERNAL_SERVER_ERROR, "Erreur interne du serveur");
    }
}
