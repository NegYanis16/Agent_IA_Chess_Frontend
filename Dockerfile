# Image du frontend Angular, en plusieurs étapes.
# Versions figées pour la reproductibilité :
#   - Node 22.24.0 (LTS, compatible Angular 19)
#   - nginx 1.30.9 (branche stable) pour servir la version de production
ARG NODE_VERSION=22.24.0
ARG NGINX_VERSION=1.30.9

# ---------- deps : dépendances exactes de package-lock.json ----------
FROM node:${NODE_VERSION}-trixie-slim AS deps

ENV NG_CLI_ANALYTICS=false

WORKDIR /app

COPY package.json package-lock.json ./
# ngx-chess-board est une bibliothèque locale (file:projects/ngx-chess-board) :
# npm a besoin de son package.json pour résoudre la dépendance.
COPY projects/ngx-chess-board/package.json projects/ngx-chess-board/
RUN --mount=type=cache,target=/root/.npm \
    npm ci --no-audit --no-fund


# ---------- dev : serveur Angular avec rechargement à chaud ----------
FROM deps AS dev

COPY . .

EXPOSE 4200

# --poll : sous Windows, les modifications des fichiers montés ne sont pas notifiées
# au conteneur, le serveur doit donc scruter les fichiers.
CMD ["npx", "ng", "serve", "--host", "0.0.0.0", "--port", "4200", "--poll", "2000"]


# ---------- build : compilation de production ----------
FROM deps AS build

COPY . .
RUN npm run build


# ---------- prod : nginx sert les fichiers statiques (étape par défaut) ----------
FROM nginx:${NGINX_VERSION}-alpine AS prod

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/chess-board /usr/share/nginx/html

EXPOSE 80
