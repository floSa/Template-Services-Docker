# Choix d'architecture

## Le besoin

Démarrer un projet perso sans recâbler les bases, le stockage et le modèle de langage, sur une
seule machine (Linux ou WSL2, carte NVIDIA). Ce qui est recopié doit être sain par défaut :
**un défaut du modèle se retrouve dans chaque projet qui en part**.

## Les solutions possibles

| Solution | Pour | Contre |
|---|---|---|
| Un fichier Compose par projet, parti de ce modèle | Simple, autonome, lisible | Les copies divergent, les correctifs ne se propagent pas |
| Des services partagés sur la machine, chaque projet s'y branche | Une seule installation à tenir à jour et à sauvegarder | Projets liés entre eux, mise en place plus longue |
| Kubernetes (k3s) | Proche de la production | Trop lourd pour un poste de travail |
| Services hébergés | Rien à exploiter | Coût, données hors de la machine |

## Retenu

**Un Compose à recopier**, avec ces règles :

| Choix | Retenu | Parce que |
|---|---|---|
| Ports | `127.0.0.1` seulement | Un port publié par Docker est [ouvert au réseau par défaut](https://docs.docker.com/engine/network/port-publishing/) |
| Démarrage | `depends_on` avec [`service_healthy`](https://docs.docker.com/compose/how-tos/startup-order/) | Sinon Compose n'attend pas que la base soit prête |
| Versions | Figées | Un `up` doit donner la même chose dans six mois ; la mise à jour devient un acte choisi |
| PostgreSQL 15 | Gardé | [Maintenu jusqu'en novembre 2027](https://www.postgresql.org/support/versioning/) ; changer de version majeure demande de migrer les données |
| MongoDB 7.0 | Gardé | [Maintenu jusqu'en août 2027](https://www.mongodb.com/legal/support-policy/lifecycles) ; même raison |
| Stockage S3 | Silo | Voir ci-dessous |
| Image Python | Miniforge, canal conda-forge | Les canaux Anaconda sont [payants au-delà de 200 personnes](https://www.anaconda.com/legal/terms/terms-of-service) |

### Stockage S3 : MinIO n'est plus maintenu

Le dépôt [minio/minio](https://github.com/minio/minio) a été **archivé en avril 2026** ; la
version communautaire n'est plus distribuée qu'en code source. Sa licence est AGPL-3.0.
[Silo](https://github.com/pgsty/silo) est une reprise communautaire, sous la même licence,
publiée par l'éditeur de Pigsty : elle lit les mêmes données et garde l'API S3 et la console.
C'est un projet porté par une petite équipe.

## Ollama ou LLM-Service ?

Les autres projets de la machine passent par **LLM-Service** (llama.cpp derrière LiteLLM) :
une seule adresse compatible OpenAI, une clé par application, un seul chargement des modèles
sur la carte graphique. Ce modèle lance encore son propre Ollama.

| | Ollama dans chaque projet (actuel) | LLM-Service partagé |
|---|---|---|
| Autonomie du projet copié | Totale | Exige le service lancé |
| Mémoire de la carte graphique | Un modèle chargé par projet | Partagée |
| Clés, suivi des appels | Aucun | Oui |
| Code de l'application | API propre à Ollama | API OpenAI, portable |

**Recommandation, non appliquée** parce qu'elle change l'usage : retirer le service `ollama`,
rejoindre le réseau `llm-net`, et lire `LLM_BASE_URL` (`http://llm-central:8080/v1`),
`LLM_API_KEY` et le modèle `chat` dans `.env`. Cela lèverait aussi l'obligation d'avoir une
carte NVIDIA pour démarrer ce modèle.

## Ce qui ferait changer

- **Plusieurs projets tournant en même temps** : partager les bases comme le modèle de
  langage, ou retirer les noms de conteneurs fixes.
- **Des données qui comptent** : sauvegardes programmées et copiées hors de la machine.
- **Accès depuis d'autres machines** : mandataire HTTPS et authentification, plutôt que
  `BIND_ADDR=0.0.0.0`.
- **Silo cesse d'être publié** : un autre stockage S3 (Garage, SeaweedFS), l'application ne
  dépendant que de l'API S3.
- **Fin de vie approchante** (été 2027) : passer à PostgreSQL 17 ou 18 et MongoDB 8.0, avec
  sauvegarde puis restauration.
