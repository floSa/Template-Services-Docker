#!/bin/sh
# Sauvegarde PostgreSQL, MongoDB et MinIO de la pile en marche.
# Usage : ./outils/sauvegarder.sh        -> sauvegardes/AAAA-MM-JJ_HHMMSS/
# Les modèles Ollama ne sont pas sauvegardés : ils se retéléchargent.
set -eu
cd "$(dirname "$0")/.."

dest="sauvegardes/$(date +%Y-%m-%d_%H%M%S)"
umask 077
mkdir -p "$dest/minio"

echo "PostgreSQL..."
docker compose exec -T postgres sh -c \
    'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists' >"$dest/postgres.sql"

echo "MongoDB..."
docker compose exec -T mongodb sh -c \
    'mongodump --quiet --archive --gzip -u "$MONGO_INITDB_ROOT_USERNAME" -p "$MONGO_INITDB_ROOT_PASSWORD" \
        --authenticationDatabase admin --db "$MONGO_INITDB_DATABASE"' >"$dest/mongodb.archive.gz"

echo "MinIO..."
docker compose run --rm --no-deps -T --user "$(id -u):$(id -g)" -e MC_CONFIG_DIR=/tmp/mc \
    -v "$PWD/$dest/minio:/sauvegarde" --entrypoint sh mc-client-init -c \
    'mc alias set local http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null &&
     mc mirror --quiet local/ /sauvegarde >/dev/null'

echo "Sauvegarde écrite dans $dest"
