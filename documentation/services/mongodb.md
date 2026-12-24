# mongodb

Base documentaire, image `mongo:7.0.50`, conteneur `mongodb_db`, port `27017`.

| Variable | Effet |
|---|---|
| `MONGO_ROOT_USERNAME`, `MONGO_ROOT_PASSWORD`, `MONGO_DB` | Compte et base créés au premier démarrage |
| `MONGO_PORT` | Port sur la machine |

[mongo/mongo-init.sh](../../mongo/mongo-init.sh) importe `mongo/Iris.csv` dans la collection
`iris`. Champs : `Id`, `SepalLengthCm`, `SepalWidthCm`, `PetalLengthCm`, `PetalWidthCm`,
`Species`.

Contrôle de santé : un `ping` sur l'adresse réseau du conteneur, muet tant que
l'initialisation n'est pas finie.
