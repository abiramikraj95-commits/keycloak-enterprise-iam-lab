# JWT Validation

The advanced application validates:

-   Signature using Keycloak JWKS
-   Issuer (`iss`)
-   Audience (`aud`)
-   Expiration (`exp`)
-   Token integrity

## Identity Consistency

The application compares:

-   Authenticated user forwarded by Apache (`RemoteUser`)
-   `preferred_username` claim from the validated JWT

Access is granted only when both values match.

This follows Zero Trust principles by requiring multiple trusted sources
to agree before authorizing access.
