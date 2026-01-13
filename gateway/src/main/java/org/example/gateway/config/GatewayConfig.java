package org.example.gateway.config;

import org.springframework.cloud.gateway.route.RouteLocator;
import org.springframework.cloud.gateway.route.builder.RouteLocatorBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@Configuration
public class GatewayConfig {

    @PostMapping("/actuator/gateway/refresh")
    public String refreshRoutes() {
        return "Routes refreshed. Please check the gateway logs.";
    }

    @Bean
    public RouteLocator customRouteLocator(RouteLocatorBuilder builder) {
        return builder.routes()
            .route("sample-app-route", r -> r
                .path("/api/**")
                .uri("http://localhost:9090"))
            .build();
    }
}

