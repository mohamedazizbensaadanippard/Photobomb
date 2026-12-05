package com.photobomb.config;

import com.photobomb.service.FileStorageService;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.CacheControl;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.concurrent.TimeUnit;

// Rend les photos accessibles par une URL : http://localhost:8080/uploads/<nomFichier>
@Configuration
public class UploadConfig implements WebMvcConfigurer {

    private final FileStorageService stockage;

    public UploadConfig(FileStorageService stockage) {
        this.stockage = stockage;
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        registry.addResourceHandler("/uploads/**")
                .addResourceLocations(stockage.getDossier().toUri().toString())
                .setCacheControl(CacheControl.maxAge(7, TimeUnit.DAYS));
    }
}
