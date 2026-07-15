# Keycloak Enterprise IAM Lab

## Overview

This repository demonstrates an end-to-end **Enterprise Identity and Access Management (IAM)** implementation using **Keycloak**, **Apache HTTP Server**, **Tomcat**, **Spring Boot**, **OpenLDAP**, and **PostgreSQL**.

The project simulates a real enterprise authentication architecture where applications are protected behind an Apache reverse proxy, users authenticate through Keycloak, identities are federated from LDAP, and backend applications validate JWT access tokens before granting access.

The lab focuses on practical IAM concepts including:

* Identity Federation
* Authentication
* Authorization
* OpenID Connect (OIDC)
* OAuth 2.0
* JWT Validation
* Reverse Proxy Authentication
* Identity Propagation
* Zero Trust Identity Verification

---

# Architecture

```text
                               +----------------+
                               |    Browser     |
                               +--------+-------+
                                        |
                                        |
                                        ▼
                    +--------------------------------------+
                    | Apache HTTP Server                   |
                    | mod_auth_openidc                     |
                    | Reverse Proxy                        |
                    +----------------+---------------------+
                                     |
                 +-------------------+-------------------+
                 |                                       |
                 ▼                                       ▼
        +------------------+                  +----------------------+
        | Keycloak         |                  | Tomcat Application   |
        | Identity Provider|                  | JWT Validation       |
        +--------+---------+                  +----------+-----------+
                 |                                       |
                 |                                       |
                 ▼                                       ▼
          +---------------+                    Spring Boot APIs
          | OpenLDAP      |
          | User Store    |
          +-------+-------+
                  |
                  ▼
          +---------------+
          | PostgreSQL    |
          | Keycloak DB   |
          +---------------+
```

---

# Components

| Component        | Purpose                        |
| ---------------- | ------------------------------ |
| Keycloak         | Identity Provider (IdP)        |
| OpenLDAP         | Enterprise User Directory      |
| PostgreSQL       | Keycloak Database              |
| Apache HTTPD     | Reverse Proxy                  |
| mod_auth_openidc | OIDC Authentication Module     |
| Tomcat           | Protected Java Web Application |
| Spring Boot      | Backend Resource Server        |
| Docker Compose   | Complete Lab Deployment        |
| pgAdmin          | PostgreSQL Administration      |

---

# Authentication Flow

## Scenario 1 – Identity Forwarding

This scenario demonstrates reverse proxy authentication.

### Flow

1. User accesses the application.
2. Apache redirects unauthenticated users to Keycloak.
3. Keycloak authenticates the user.
4. Apache receives the authenticated identity.
5. Apache forwards the authenticated identity to Tomcat.
6. Tomcat trusts the reverse proxy and grants access.

---

## Scenario 2 – Zero Trust Token Validation

This scenario demonstrates end-to-end token validation.

### Flow

1. User browses to the protected application.
2. Apache detects an unauthenticated request.
3. Apache redirects the user to Keycloak.
4. User authenticates against the LDAP-federated Keycloak realm.
5. Keycloak issues an Access Token.
6. Apache forwards the Access Token to Tomcat.
7. Tomcat validates:

   * JWT Signature
   * Issuer (`iss`)
   * Audience (`aud`)
   * Expiration (`exp`)
   * Keycloak JWKS
8. Tomcat extracts the authenticated username from the validated JWT.
9. Tomcat compares the JWT username with the authenticated user forwarded by Apache.
10. Access is granted only if both identities match.

---

# Security Controls Implemented

* HTTPS communication
* OpenID Connect authentication
* OAuth 2.0 Authorization
* JWT Signature Verification
* JWKS Key Retrieval
* Reverse Proxy Authentication
* Identity Propagation
* Identity Consistency Validation
* Issuer Validation
* Audience Validation
* Token Lifetime Validation
* Zero Trust Identity Verification

---

# Features

* Keycloak Identity Provider
* LDAP User Federation
* PostgreSQL Persistence
* Apache Reverse Proxy
* Apache mod_auth_openidc Integration
* Tomcat Protected Application
* Spring Boot Backend
* JWT Validation
* Access Token Inspection
* Dockerized Deployment

---

# Skills Demonstrated

## Identity & Access Management

* Authentication
* Authorization
* Identity Federation
* LDAP Integration
* OAuth 2.0
* OpenID Connect
* JWT Processing
* Access Token Validation
* Identity Propagation

## Security

* TLS/HTTPS
* Reverse Proxy Security
* Zero Trust Principles
* Public Key Cryptography
* Signature Verification
* Secure Gateway Design

## Infrastructure

* Docker
* Docker Compose
* Apache HTTP Server
* PostgreSQL
* Tomcat
* Spring Boot
* OpenLDAP

---

# Repository Structure

```text
keycloak-enterprise-iam-lab/

├── apache/
│   ├── dockerfile
│   ├── apache2.conf
│   ├── sites-available/
│   └── generate-cert.sh
│
├── springboot-backend/
│
├── tomcat/
│
├── tomcat-advanced/
│
├── docker-compose.yml
├── users.ldif
├── groups.ldif
├── test_users.ldif
├── generate_groups.sh
├── testusers.sh
├── .env.example
└── README.md
```

---

# Running the Lab

## Prerequisites

* Docker
* Docker Compose

---

## Clone Repository

```bash
git clone <repository-url>
cd keycloak-enterprise-iam-lab
```

---

## Configure Environment

Copy the example environment file.

```bash
cp .env.example .env
```

Update the values inside `.env`.

---

## Start the Lab

```bash
docker compose up -d
```

---

## Access Services

| Service           | URL                         |
| ----------------- | --------------------------- |
| Keycloak          | https://localhost:8443      |
| Apache (Basic)    | https://localhost           |
| Apache (Advanced) | https://localhost:9443/app2 |
| Tomcat            | http://localhost:8081       |
| Advanced Tomcat   | http://localhost:9082       |
| phpLDAPAdmin      | http://localhost:8090       |
| pgAdmin           | http://localhost:5050       |

---

# Challenges Solved

During the implementation of this lab the following challenges were addressed:

* Configured Keycloak with PostgreSQL persistence
* Integrated LDAP user federation
* Configured Apache `mod_auth_openidc`
* Enabled HTTPS using self-signed certificates
* Implemented JWT validation using Keycloak JWKS
* Implemented identity propagation through Apache
* Verified identity consistency between Apache and JWT claims
* Dockerized the complete environment

---

# Future Improvements

* Replace self-signed certificates with certificates from a trusted CA
* Deploy using Kubernetes
* Integrate Microsoft Entra ID as an external Identity Provider
* Implement Multi-Factor Authentication (MFA)
* Add refresh token handling
* Implement role-based authorization examples
* Add CI/CD pipeline for automated deployment

---

# Disclaimer

This project is intended for educational and demonstration purposes. Development-mode configurations and self-signed certificates are used to simplify local deployment and should not be used in production environments.
