# Troubleshooting

## Common Issues

### Apache default page

Verify the correct virtual host and application path.

### Keycloak HTTPS

Confirm certificates are mounted and HTTPS is enabled.

### Invalid issuer or audience

Check Keycloak realm URL and client configuration.

### Signature validation failures

Verify JWKS endpoint accessibility and token issuer.

### Docker networking

Ensure all services are attached to the same Docker network.

### Environment variables

Store credentials in `.env`; commit only `.env.example`.
