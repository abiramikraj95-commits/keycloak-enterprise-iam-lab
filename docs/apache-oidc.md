# Apache OIDC Integration

This project uses Apache HTTPD with `mod_auth_openidc`.

## Responsibilities

-   Redirect unauthenticated users to Keycloak
-   Maintain authenticated session
-   Forward authenticated identity
-   Forward access token
-   Reverse proxy requests to Tomcat

## Benefits

-   Centralized authentication
-   Applications do not manage login directly
-   Consistent security across applications
