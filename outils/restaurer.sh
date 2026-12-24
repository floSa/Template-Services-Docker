#!/bin/sh
# Remet une sauvegarde dans la pile en marche. REMPLACE les données actuelles
# des bases ; dans MinIO, les objets de même nom sont écrasés.
# Usage : ./outils/restaurer.sh sauvegardes/AAAA-MM-JJ_HHMMSS
set -eu
[ $# -eq 1 ] && [ -f "$1/postgres.sql" ] || {
    echo "Usage : $0 sauvegardes/<dossier>"
    exit 1
}
src="$(cd "$1" && pwd)"
cd "$(dirname "$0")/.."

echo "PostgreSQL..."
docker compose exec -T postgres sh -c \
    'psql -q -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' <"$src/postgres.sql" >/dev/null

echo "MongoDB..."
docker compose exec -T mongodb sh -c \
    'mongorestore --quiet --drop --archive --gzip -u "$MONGO_INITDB_ROOT_USERNAME" -p "$MONGO_INITDB_ROOT_PASSWORD" \
        --authenticationDatabase admin' <"$src/mongodb.archive.gz"

echo "MinIO..."
docker compose run --rm --no-deps -T --user "$(id -u):$(id -g)" -e MC_CONFIG_DIR=/tmp/mc \
    -v "$src/minio:/sauvegarde:ro" --entrypoint sh mc-client-init -c \
    'mc alias set local http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null &&
     mc mirror --quiet --overwrite /sauvegarde local/ >/dev/null'

echo "Restauration terminée depuis $src"
