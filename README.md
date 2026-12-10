# Agent IA Chess — Frontend

Interface Angular du POC d'agent IA d'entraînement aux ouvertures d'échecs pour la Fédération Française des Échecs (FFE).

L'application proposera :

- un échiquier interactif (ngx-chess-board) ;
- un échange avec l'agent IA, qui commente la position en cours (FEN) ;
- l'affichage des coups de théorie, de l'évaluation Stockfish et de vidéos YouTube liées à la position.

L'API est développée dans le dépôt [Agent_IA_Chess_Backend](https://github.com/NegYanis16/Agent_IA_Chess_Backend).

## Base du projet

Le projet part de [material-chessboard](https://github.com/OpenClassrooms-Student-Center/material-chessboard)
(licence MIT, voir [LICENSE](LICENSE)) : une application Angular 19 qui contient la bibliothèque
`ngx-chess-board` dans `projects/ngx-chess-board/`, adaptée à Angular 19 (la version publiée sur npm
s'arrête à Angular 17).

Changements par rapport à la base :

- dépendances inutilisées retirées : Firebase, HuggingFace, Azure, axios, tslint, codelyzer, protractor (e2e) ;
- `lodash` déclaré explicitement (il est importé par la bibliothèque) ;
- `stockfish.wasm` et les en-têtes COOP/COEP retirés : Stockfish tourne côté backend, et ces en-têtes
  bloqueraient l'intégration des vidéos YouTube ;
- script Chart.js chargé depuis un CDN retiré (Chart.js est déjà installé via npm) ;
- `environment.ts` contient l'URL de l'API à la place de la configuration Firebase.

## Prérequis

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Docker Compose v2 inclus)
- Git

Node.js n'a **pas** besoin d'être installé : npm et Angular CLI tournent dans un conteneur.

## Démarrage (développement)

```bash
cp .env.example .env          # facultatif : pour changer le port
docker compose up -d --build
```

L'application est servie sur http://localhost:4200. La première compilation prend une quinzaine de secondes.

- Suivre la compilation : `docker compose logs -f frontend`
- Arrêter : `docker compose down`

`src/` et `projects/` sont montés dans le conteneur : chaque modification déclenche une recompilation
et le navigateur se recharge. Après un changement de `package.json`, `angular.json` ou `tsconfig*.json`,
relancer `docker compose up -d --build`.

### Commandes Angular et npm

```bash
# Générer un composant (les fichiers apparaissent dans src/ grâce au montage)
docker compose exec frontend npx ng generate component components/mon-composant

# Ajouter une dépendance : met à jour package.json et package-lock.json, puis reconstruire l'image
docker run --rm -v "${PWD}:/app" -w /app node:22.24.0-trixie-slim npm install <paquet> --package-lock-only
docker compose up -d --build
```

## Version de production

L'étape par défaut du `Dockerfile` compile l'application et la sert avec nginx :

```bash
docker build -t chess-agent-frontend:prod .
docker run --rm -p 4380:80 chess-agent-frontend:prod      # http://localhost:4380
```

Pour la démonstration, le `docker-compose.yml` global pourra construire cette image.

## Configuration

| Où | Variable | Défaut | Rôle |
|---|---|---|---|
| `.env` | `FRONTEND_PORT` | `4200` | Port exposé sur la machine hôte (le conteneur écoute sur 4200) |
| `src/environments/environment*.ts` | `apiUrl` | `http://localhost:8000/api/v1` | URL de l'API backend |

L'URL de l'API est fixée à la compilation (fonctionnement standard d'Angular).

## Versions figées

| Outil | Version | Où |
|---|---|---|
| Node.js | 22.24.0 (LTS) | `Dockerfile` (`ARG NODE_VERSION`) |
| nginx | 1.30.9 | `Dockerfile` (`ARG NGINX_VERSION`) |
| Angular | 19.2 | `package-lock.json` |
| TypeScript | 5.5.4 | `package-lock.json` |

Les dépendances sont installées avec `npm ci`, à l'identique de `package-lock.json`.

## Structure

```
Agent_IA_Chess_Frontend/
├── src/
│   ├── app/
│   │   ├── chessboard/            # Page principale : échiquier, historique des coups
│   │   └── components/            # actions, moves, settings
│   ├── assets/pieces/             # Pièces SVG
│   ├── environments/              # Configuration (URL de l'API)
│   └── main.ts                    # Démarrage de l'application
├── projects/ngx-chess-board/      # Bibliothèque d'échiquier (source, compatible Angular 19)
├── Dockerfile                     # Étapes deps → dev (ng serve) → build → prod (nginx)
├── docker-compose.yml             # Développement dans Docker
├── nginx.conf                     # Configuration nginx de l'image de production
└── .env.example                   # Modèle de configuration
```

## Organisation des dépôts

Les deux dépôts doivent être clonés côte à côte :

```
Agent_IA/
├── Agent_IA_Chess_Backend/
└── Agent_IA_Chess_Frontend/   ← ce dépôt
```

| Service | URL en développement |
|---|---|
| Frontend Angular | http://localhost:4200 |
| API backend | http://localhost:8000/api/v1 |
