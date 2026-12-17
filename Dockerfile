FROM maven:3.9.11-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -DskipTests dependency:go-offline
COPY src src
RUN mvn -B -DskipTests package \
    && mkdir -p /out \
    && cp target/sb-rent-be-*.jar /out/app.jar

FROM eclipse-temurin:21-jre
WORKDIR /app
ENV SPRING_JPA_SHOW_SQL=false
COPY --from=build /out/app.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
