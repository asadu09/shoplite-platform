
# Stage 1: Build Spring Boot application
FROM maven:3.9-eclipse-temurin-21 AS builder

WORKDIR /app

# Copy Maven dependency definitions
COPY pom.xml .

# Download dependencies
RUN mvn -B dependency:go-offline

# Copy application source
COPY src ./src

# Package the application
RUN mvn -B clean package -DskipTests

# Stage 2: Lightweight Java runtime
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Copy packaged JAR
COPY --from=builder /app/target/order-service.jar /app/order-service.jar

# Run as non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# Orders API port
EXPOSE 8082

# Start Spring Boot
ENTRYPOINT ["java", "-jar", "/app/order-service.jar"]
