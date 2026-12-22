
# Build Spring Boot application
FROM eclipse-temurin:25-jdk AS build

WORKDIR /app

# Copy Maven Wrapper
COPY mvnw .
COPY .mvn/ .mvn/

# Copy project
COPY pom.xml .
COPY src ./src

# Build application
RUN chmod +x mvnw
RUN ./mvnw -B clean package -DskipTests

# Production runtime
FROM eclipse-temurin:25-jre

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
