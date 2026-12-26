package com.photobomb.config;

import com.photobomb.service.JwtService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

// Execute avant chaque controller : refuse la requete (401) si le jeton est absent ou invalide.
@Component
public class JwtInterceptor implements HandlerInterceptor {

    private final JwtService jwtService;

    public JwtInterceptor(JwtService jwtService) {
        this.jwtService = jwtService;
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws Exception {
        // Le navigateur envoie d'abord une requete OPTIONS (CORS) sans token : on la laisse passer
        if ("OPTIONS".equalsIgnoreCase(request.getMethod())) {
            return true;
        }

        String entete = request.getHeader("Authorization");
        if (entete != null && entete.startsWith("Bearer ")) {
            Long userId = jwtService.lireUserId(entete.substring(7));
            if (userId != null) {
                request.setAttribute("userId", userId);
                return true;
            }
        }

        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"message\":\"Token manquant ou invalide\"}");
        return false;
    }
}
