package com.mylab.iam;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class IdentityController {

    @GetMapping("/diagnostics")
    public Map<String, Object> getIdentityClaims(@AuthenticationPrincipal Jwt jwt) {
        Map<String, Object> diagnostics = new HashMap<>();
        
        // Extract parsed OIDC claims natively from the Spring Security context
        diagnostics.put("status", "SUCCESS_ACCESS_GRANTED");
        diagnostics.put("username", jwt.getClaimAsString("preferred_username"));
        diagnostics.put("email", jwt.getClaimAsString("email"));
        diagnostics.put("token_issuer", jwt.getIssuer().toString());
        diagnostics.put("token_audience", jwt.getAudience());
        diagnostics.put("expires_at", jwt.getExpiresAt());
        
        return diagnostics;
    }
}