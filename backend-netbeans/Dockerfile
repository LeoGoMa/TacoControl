FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -q package -DskipTests

FROM tomcat:11.0.27-jdk21-temurin
ENV TZ=America/Mexico_City
ENV CATALINA_OPTS="-Xms64m -Xmx256m"
COPY --from=build /app/target/tacocontrol.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
