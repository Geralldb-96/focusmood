package com.focusmood.common.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.info.License;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Metadatos y esquema JWT visibles en OpenAPI y Swagger UI. */
@Configuration
public class OpenApiConfig {

    @Bean
    OpenAPI focusMoodOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("FocusMood API")
                        .version("1.0.0")
                        .description("API REST para bienestar y organización académica con recomendaciones de IA.")
                        .contact(new Contact().name("FocusMood"))
                        .license(new License().name("Uso académico")))
                .components(new Components().addSecuritySchemes("bearerAuth",
                        new SecurityScheme()
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")
                                .description("Token de acceso obtenido en /api/v1/auth/login")));
    }
}
