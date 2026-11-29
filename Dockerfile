# syntax=docker/dockerfile:1
FROM eclipse-temurin:21-jre-alpine

# Usuario sin privilegios: el proceso no corre como root dentro del contenedor.
RUN addgroup -S app && adduser -S -G app app
WORKDIR /app

# El agente se verifica contra su SHA-256 (el mismo artefacto que publica Maven Central).
ADD --chown=app:app --checksum=sha256:aacb466c39fb64a81efb4fd074681680f268509d32360c41918e0faad8e91a75 \
    https://download.newrelic.com/newrelic/java-agent/newrelic-agent/8.15.0/newrelic-agent-8.15.0.jar /app/newrelic.jar
COPY --chown=app:app build/libs/app.jar app.jar

# El agente escribe sus logs en /app/logs, así que el directorio tiene que ser del usuario.
RUN chown app:app /app
USER app

EXPOSE 8080
ENTRYPOINT ["java", "-javaagent:/app/newrelic.jar", "-jar", "app.jar"]
