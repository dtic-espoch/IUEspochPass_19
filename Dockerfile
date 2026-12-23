FROM node:22-alpine AS build

WORKDIR /usr/src/app

ARG BUILD_CONFIG=production
ARG BUILD_VERSION=dev

COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi

COPY . .
RUN npx ng build --configuration=${BUILD_CONFIG} \
    && printf '{"version":"%s"}\n' "${BUILD_VERSION}" > dist/iuespoch-pass-19/browser/version.json

FROM nginx:alpine AS production

ENV TZ=America/Guayaquil
RUN apk add --no-cache tzdata

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /usr/src/app/dist/iuespoch-pass-19/browser /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
