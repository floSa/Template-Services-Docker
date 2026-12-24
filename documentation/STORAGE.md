# Données

## 1. Où elles vivent

| Service | Emplacement | Sauvegardé |
|---|---|---|
| `postgres` | volume `postgres_data` | ✅ |
| `mongodb` | volume `mongodb_data` | ✅ |
| `minio` | dossier `./minio/data` | ✅ |
| `ollama` | volume `ollama_data` | ❌ (les modèles se retéléchargent) |

---

## 2. Sauvegarder et restaurer

La pile doit tourner.

```bash
./outils/sauvegarder.sh
./outils/restaurer.sh sauvegardes/AAAA-MM-JJ_HHMMSS
```

| Fichier produit | Contenu |
|---|---|
| `postgres.sql` | La base `POSTGRES_DB` (`pg_dump`) |
| `mongodb.archive.gz` | La base `MONGO_DB` (`mongodump`) |
| `minio/` | Les objets de tous les buckets |

La restauration **remplace** les tables et collections sauvegardées, et écrase les objets de
même nom sans supprimer les autres.

Non couvert : les autres bases, les comptes, les règles et versions des buckets. Les
sauvegardes restent sur la même machine : les copier ailleurs.

Essai du 24/12/2026 : sauvegarde, destruction des volumes et des buckets, restauration ; les
mêmes 155 lignes, 155 documents et 3 objets sont revenus.

---

## 3. Remise à zéro

```bash
docker compose down -v        # efface les volumes postgres, mongodb et ollama
```

`./minio/data` est un dossier : `down -v` ne le touche pas. Le vider depuis la console S3.
