# Authentication Flow

1.  User browses to the protected application.
2.  Apache detects no authenticated session.
3.  User is redirected to Keycloak.
4.  Keycloak authenticates the user (LDAP federation).
5.  Keycloak issues tokens.
6.  Apache establishes the authenticated session.
7.  Apache forwards identity and access token to Tomcat.
8.  Application authorizes the request.

## Tokens

-   ID Token: identity information.
-   Access Token: authorization for backend APIs.
