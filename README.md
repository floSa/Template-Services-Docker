# Template-services-docker

**Un point de départ Docker Compose à recopier : PostgreSQL, MongoDB, un stockage S3, un modèle de langage local (Ollama), un conteneur Python et une page Streamlit de vérification, remplis avec le jeu Iris.**

![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15.20-336791?logo=postgresql&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-7.0-47A248?logo=mongodb&logoColor=white)
![Streamlit](https://img.shields.io/badge/Streamlit-1.60.0-FF4B4B?logo=streamlit&logoColor=white)

Pour du développement sur une seule machine, pas pour de la production.

## Architecture

| Service | Image | Rôle |
|---|---|---|
| `postgres` | `postgres:15.20` | Base relationnelle, table `iris` |
| `mongodb` | `mongo:7.0.50` | Base documentaire, collection `iris` |
| `minio` | `pgsty/silo` (suite de MinIO) | Stockage d'objets compatible S3 |
| `mc-client-init` | `pgsty/silo` | Crée le bucket et y copie deux images, puis s'arrête |
| `ollama` | `ollama/ollama:0.40.25` | Modèle de langage local, carte NVIDIA requise |
| `miniconda` | `./python` (Miniforge) | Écrit et relit dans les deux bases |
| `streamlit` | `./streamlit` | Page web qui essaie chaque service |

```mermaid
flowchart TB
  user[Navigateur] --> st[Streamlit]
  st --> pg[(PostgreSQL)]
  st --> mo[(MongoDB)]
  st --> s3[(Silo S3)]
  st --> ml[Ollama]
  py[Python] --> pg
  py --> mo
  mc[mc-client-init] --> s3
```

## Documentation

| Document | Contenu |
|---|---|
| [CHOIX_ARCHITECTURE.md](documentation/CHOIX_ARCHITECTURE.md) | Besoin, solutions possibles, choix, ce qui les ferait changer |
| [architecture.md](documentation/architecture.md) | Démarrage, réseau, mémoire, ce qu'il faut changer en recopiant |
| [STORAGE.md](documentation/STORAGE.md) | Données, sauvegarde, restauration, remise à zéro |
| [SECURITY.md](documentation/SECURITY.md) | Secrets, ports, risques restants |
| [services/](documentation/services/) | Une fiche par service |

## Démarrage

Prérequis : Docker avec Compose ; une carte NVIDIA et le
[NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
pour `ollama`.

```bash
cp .env.example .env      # puis remplir les trois mots de passe
docker compose up -d --build
docker compose ps         # les services doivent passer à « healthy »
```

Au premier démarrage, `ollama` télécharge `phi4-mini:latest`.

| Accès (depuis cette machine seulement) | Adresse |
|---|---|
| Page de vérification | http://localhost:8501 |
| Console S3 | http://localhost:9001 |
| API S3 | http://localhost:9000 |
| API Ollama | http://localhost:11434 |
| PostgreSQL | `localhost:5432` |
| MongoDB | `localhost:27017` |

**Copie clonée avant décembre 2026** : `.env` et `minio/data/` étaient suivis par git, et la
mise à jour les **efface** du dossier. Avant de tirer :
`cp .env ../env.sauve && cp -a minio/data ../minio-data.sauve`, puis les remettre en place.

## Configuration

Tout est dans `.env` ; la liste complète est dans [.env.example](.env.example).

| Variable | Défaut | Effet |
|---|---|---|
| `POSTGRES_PASSWORD`, `MONGO_ROOT_PASSWORD`, `MINIO_ROOT_PASSWORD` | aucun | Obligatoires : sans eux, Compose refuse de démarrer |
| `BIND_ADDR` | `127.0.0.1` | Adresse d'écoute des ports publiés |
| `*_PORT` | ceux du tableau ci-dessus | Port sur la machine ; les conteneurs ne sont pas touchés |
| `*_MEM` | 256 Mo à 8 Go | Plafond de mémoire du service |
| `OLLAMA_ORIGINS` | vide | Sites web en plus de cette machine autorisés à appeler Ollama |

## Sauvegarde

```bash
./outils/sauvegarder.sh                         # écrit sauvegardes/<date>/
./outils/restaurer.sh sauvegardes/<date>        # remplace les données actuelles
```

## Limites connues

- Les noms des conteneurs sont fixes : **deux copies du modèle ne tournent pas en même temps**
  sans changer les `container_name` et les ports.
- Sans carte NVIDIA, `docker compose up` échoue sur `ollama`.
- Le conteneur Python ajoute deux lignes dans chaque base à chaque démarrage.
- Aucune suite de tests automatique.

## Structure du projet

```text
docker-compose.yml     les sept services
.env.example           réglages à copier en .env
outils/                sauvegarde et restauration
postgres/ mongo/       initialisation et Iris.csv
minio/                 images de démonstration et script d'amorçage
ollama/entrypoint.sh   démarrage et téléchargement du modèle
python/ streamlit/     les deux images construites ici
documentation/         cette documentation
```

## Licences & composants

| Composant | Rôle | Licence |
|---|---|---|
| PostgreSQL | Base relationnelle | [PostgreSQL License](https://www.postgresql.org/about/licence/) |
| MongoDB | Base documentaire | [SSPL](https://www.mongodb.com/legal/licensing/community-edition) |
| [Silo](https://github.com/pgsty/silo) et son client `mc` | Stockage S3 | AGPL-3.0 |
| Ollama | Serveur de modèles | MIT |
| `phi4-mini` (Microsoft) | Modèle de langage | MIT, à confirmer |
| Miniforge | Base de l'image Python | BSD-3-Clause |
| Streamlit | Page web | Apache-2.0 |
| pandas, SQLAlchemy, pymongo, psycopg2 et autres | Bibliothèques | BSD, MIT, Apache-2.0, LGPL (psycopg2) |
| **Ce projet** | Code | **GPL-3.0**, voir [LICENSE](LICENSE) |
