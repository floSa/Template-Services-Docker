# mc-client-init

Tâche jouée à chaque `up`, puis arrêtée. Même image que `minio`.

[minio/init/init.sh](../../minio/init/init.sh) :

1. enregistre le serveur avec `mc alias set` (le mot de passe peut contenir `@` ou `/`) ;
2. crée le bucket `MINIO_BUCKET_NAME` s'il manque ;
3. copie `minio/images/` dedans (les objets de même nom sont réécrits).
