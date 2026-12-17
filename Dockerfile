# Étage 1 : on compile avec Maven et un JDK complet
# $BUILDPLATFORM : Maven tourne en natif sur la machine de build, le jar est le même pour toutes les archis
FROM --platform=$BUILDPLATFORM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /app
# pom.xml seul d'abord : tant qu'il ne bouge pas, les dépendances restent en cache
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B clean package -DskipTests

# Étage 2 : juste un JRE et le jar autonome
FROM eclipse-temurin:25-jre-noble
WORKDIR /app
# demo-cicd-*.jar et pas *.jar : target/ contient aussi original-demo-cicd-*.jar
COPY --from=build /app/target/demo-cicd-*.jar app.jar
USER 1000:1000
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
