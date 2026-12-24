# miniconda

Conteneur Python (Miniforge, malgré le nom gardé), conteneur `miniconda_app`, aucun port.

| Fichier | Rôle |
|---|---|
| [python/Dockerfile](../../python/Dockerfile) | Image et environnement conda `mon_env_test` |
| [python/environment.yml](../../python/environment.yml) | Python 3.12 et bibliothèques figées |
| [python/entrypoint.sh](../../python/entrypoint.sh) | Attend PostgreSQL, lance le script, reste en vie |
| [python/src/connexion_bdd.py](../../python/src/connexion_bdd.py) | Ajoute deux lignes dans chaque base et relit les trois dernières |

`SQLAlchemy` reste en 2.0 : la 2.1 change le
[pilote PostgreSQL par défaut](https://docs.sqlalchemy.org/en/21/changelog/migration_21.html).

```bash
docker compose logs -f miniconda
docker exec -it miniconda_app bash
```

Le notebook `python/src/connexion_bdd.ipynb` n'a pas été rejoué.
