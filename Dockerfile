
# ==========================================
# BUILD STAGE - Java 25 + Maven 3.9.12
# ==========================================
FROM maven:3.9.12-eclipse-temurin-25 AS build

WORKDIR /app

# Copy Maven configuration and source code
COPY pom.xml .
COPY src ./src

# Build Spring Boot executable JAR
# Using Maven directly avoids Maven Wrapper issues
RUN mvn -B clean package -DskipTests

# ==========================================
# RUNTIME STAGE - Java 25
# ==========================================
FROM eclipse-temurin:25-jre

USER root

# Create non-root application user
RUN groupadd --system --gid 1000 appgroup \
    && useradd --system --uid 1000 --gid 1000 \
       --no-create-home appuser

WORKDIR /

# Copy generated Spring Boot JAR
COPY --from=build /app/target/*.jar /application.jar

# JVM options
ENV JAVA_TOOL_OPTIONS="-Dfile.encoding=UTF-8 -Dsun.jnu.encoding=UTF-8"

# Application port
EXPOSE 8080

# Management port
EXPOSE 8081

# Run as non-root user
USER 1000:1000

ENTRYPOINT ["java", "-jar", "/application.jar", "--spring.config.additional-location=optional:file:/var/secrets/application-server.yaml", "--spring.profiles.active=server"]
