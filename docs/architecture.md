# Architecture

## Overview

This lab demonstrates an enterprise IAM architecture using Keycloak,
Apache HTTPD, OpenLDAP, PostgreSQL, Tomcat and Spring Boot.

## Components

-   Keycloak: Identity Provider
-   OpenLDAP: User federation source
-   PostgreSQL: Keycloak persistence
-   Apache HTTPD + mod_auth_openidc: Reverse proxy and OIDC client
-   Tomcat: Protected Java application
-   Spring Boot: Backend API / resource server

## Trust Flow

Browser → Apache → Keycloak → Apache → Tomcat

Apache authenticates users and forwards authenticated requests to
backend applications.

## Security

-   HTTPS
-   OIDC
-   JWT
-   Reverse proxy
-   Zero Trust validation
