# === STAGE 1: Compile and Package the Java Application ===
FROM maven:3.9.6-eclipse-temurin-17-alpine AS build
WORKDIR /build

# Copy the build configuration file
COPY pom.xml .

# Copy the entire source code directory
COPY src ./src

# Compile and package the application inside the container (skipping tests for speed)
RUN mvn clean package -DskipTests

# === STAGE 2: Create the Final Lightweight Runtime Image ===
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Copy the compiled jar directly from Stage 1 (the build container)
COPY --from=build /build/target/spring-keycloak-gate-1.0.0-SNAPSHOT.jar app.jar

# Inform the container engine to expose the inner Spring runtime port
EXPOSE 8082

# Command to launch the Spring Boot engine on startup
ENTRYPOINT ["java", "-jar", "app.jar"]