# Stage 1: Build with Maven and Java 17
FROM maven:3.9.9-eclipse-temurin-17-alpine AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline -B
COPY src ./src
RUN mvn clean package -DskipTests -B

# Stage 2: Minimal JRE Runtime with Non-Root User
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

RUN apk update && apk upgrade --no-cache \
    && addgroup -S ouslgroup && adduser -S ousluser -G ouslgroup
COPY --from=build /app/target/ousl-lab-spring-api-0.0.1-SNAPSHOT.jar app.jar
RUN chown -R ousluser:ouslgroup /app

USER ousluser
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]