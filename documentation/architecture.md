# Architecture

Le schéma et la liste des services sont dans le [README](../README.md#architecture) ; les
raisons des choix dans [CHOIX_ARCHITECTURE.md](CHOIX_ARCHITECTURE.md).

## 1. Ordre de démarrage

1. `postgres` et `mongodb` s'initialisent avec `Iris.csv` (150 lignes), seulement quand leur
   volume est vide. Ils ne sont « healthy » qu'une fois l'initialisation finie.
2. `minio` démarre ; une fois sain, `mc-client-init` remplit le bucket et s'arrête.
3. `miniconda` attend les deux bases ; `streamlit` attend les bases et `minio`.
4. `ollama` démarre à part : personne ne l'attend. S'il manque, seule sa page affiche une erreur.

---

## 2. Réseau

Un réseau `app-network`. Entre conteneurs, on utilise **le nom du service et le port
interne** (`postgres:5432`, `mongodb:27017`, `minio:9000`, `ollama:11434`) ; ces valeurs sont
posées dans [docker-compose.yml](../docker-compose.yml). Les `*_PORT` de `.env` ne changent
que le port ouvert sur la machine.

---

## 3. Mémoire

| Service | Plafond | Variable |
|---|---|---|
| `ollama` | 8 Go | `OLLAMA_MEM` |
| `mongodb`, `miniconda` | 2 Go | `MONGO_MEM`, `PYTHON_MEM` |
| `postgres`, `streamlit`, `minio` | 1 Go | `POSTGRES_MEM`, `STREAMLIT_MEM`, `MINIO_MEM` |
| `mc-client-init` | 256 Mo | fixe |

Ce sont des plafonds de départ, non mesurés sous charge.

---

## 4. En recopiant le modèle

1. Changer les sept `container_name` (ou les supprimer) et les ports si une autre copie tourne.
2. Créer `.env` à partir de `.env.example`, avec de nouveaux mots de passe.
3. Retirer les services inutiles, avec les `depends_on` qui les citent.
4. Remplacer le jeu Iris et les images de démonstration.
5. Vérifier les versions figées dans `docker-compose.yml` et les `Dockerfile`.

`MONGO_HOST`, lu par d'anciens `.env`, n'a plus d'effet dans les conteneurs.
