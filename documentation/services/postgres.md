# postgres

Base relationnelle, image `postgres:15.20`, conteneur `postgres_db`, port `5432`.

| Variable | Effet |
|---|---|
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Compte et base créés au premier démarrage |
| `POSTGRES_PORT` | Port sur la machine |

[postgres/init.sql](../../postgres/init.sql) crée la table `iris` et y charge
`postgres/Iris.csv`, **seulement si le volume est vide**.

Contrôle de santé : `pg_isready -h 127.0.0.1`. Le `-h` évite de se dire prêt pendant
l'initialisation.
