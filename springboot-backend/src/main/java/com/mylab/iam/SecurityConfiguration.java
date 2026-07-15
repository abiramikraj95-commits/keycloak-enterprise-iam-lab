package com.mylab.iam;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfiguration {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            // 1. Disable CSRF for stateless programmatic endpoints
            .csrf(csrf -> csrf.disable())
            
            // 2. Define strict endpoint perimeters
            .authorizeHttpRequests(auth -> auth
                // Public diagnostic route allowed to bypass authentication entirely
                .requestMatchers("/api/dump-headers").permitAll()
                
                // Your production diagnostic endpoint requiring a valid JWT
                .requestMatchers("/api", "/api/", "/api/**").authenticated()
                
                // Catch-all safety rule to deny anything else
                .anyRequest().denyAll()
            )
            
            // 3. Enable validation for incoming OAuth2 JWT Bearer Tokens
            .oauth2ResourceServer(oauth2 -> oauth2
                .jwt(jwt -> {})
            );

        return http.build();
    }
}