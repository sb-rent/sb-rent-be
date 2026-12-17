package com.sbrent.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI sbRentOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("SB Rent MVP API")
                        .version("0.0.1")
                        .description("REST API for SB Rent MVP property, property type, media, and photo album resources."));
    }
}
