FROM maven:3.9.4-eclipse-temurin-17 AS build
WORKDIR /workspace

# copy pom and maven wrapper files first for caching
COPY pom.xml ./
COPY mvnw* ./
COPY src src

RUN mvn -B -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app

ARG JAR_FILE=target/*.jar
COPY --from=build /workspace/${JAR_FILE} app.jar

EXPOSE 8080
ENTRYPOINT ["java","-jar","/app/app.jar"]
