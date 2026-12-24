# minio

Stockage d'objets compatible S3. Image `pgsty/silo` (suite de MinIO), conteneur
`minio_server`, ports `9000` (API) et `9001` (console).

| Variable | Effet |
|---|---|
| `MINIO_ROOT_USER`, `MINIO_ROOT_PASSWORD` | Compte administrateur (mot de passe de 8 caractères au moins) |
| `MINIO_PORT`, `MINIO_CONSOLE_PORT` | Ports sur la machine |

Données dans `./minio/data`. Contrôle de santé : `GET /minio/health/live`.

La version est figée avec son empreinte. La mettre à jour :
[notes de version](https://github.com/pgsty/silo/releases), à lire avant, et sauvegarde
préalable.
