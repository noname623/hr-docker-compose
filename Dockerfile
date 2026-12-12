FROM eclipse-temurin:17-jdk-jammy AS java-build
WORKDIR /src
COPY hr-account/gradle/ gradle/
COPY hr-account/gradlew hr-account/build.gradle hr-account/settings.gradle hr-account/gradle.properties ./
COPY hr-account/src/ src/
RUN sed -i 's/\r$//' gradlew && sh gradlew --no-daemon bootJar

FROM node:22-bookworm-slim AS ui-build
WORKDIR /src
COPY ht-account-front/package*.json ./
RUN npm ci --no-audit --no-fund
COPY ht-account-front/src/ src/
COPY ht-account-front/public/ public/
COPY ht-account-front/index.html ht-account-front/vite.config.js ./
RUN npm run build -- --configLoader native

FROM eclipse-temurin:17-jre-jammy AS backend
WORKDIR /srv/hrsystem
COPY --from=java-build /src/build/libs/*.jar app.jar
COPY ht-account-front/deploy/login/as-login.html login/as-login.html
COPY docker-runtime.properties /srv/hrsystem/docker-runtime.properties
ENV SPRING_CONFIG_ADDITIONAL_LOCATION=file:/srv/hrsystem/docker-runtime.properties
ENTRYPOINT ["java", "-jar", "/srv/hrsystem/app.jar"]

FROM nginx:stable-alpine AS web
COPY --from=ui-build /src/dist/ /usr/share/nginx/html/
COPY ht-account-front/nginx.conf /etc/nginx/conf.d/default.conf
