# ollama

Serveur de modèles, image `ollama/ollama:0.40.25`, conteneur `ollama-server`, port `11434`.
Réserve **une carte NVIDIA**.

[ollama/entrypoint.sh](../../ollama/entrypoint.sh) lance le serveur et télécharge
`phi4-mini:latest` s'il manque. Sans réseau, un modèle déjà présent suffit ; si le
téléchargement échoue, le serveur reste en marche.

| Variable | Défaut | Effet |
|---|---|---|
| `OLLAMA_PORT` | `11434` | Port sur la machine |
| `OLLAMA_KEEP_ALIVE` | `5m` | Temps de maintien du modèle en mémoire |
| `OLLAMA_DEBUG` | `false` | Journaux détaillés |
| `OLLAMA_ORIGINS` | vide | Origines web autorisées [en plus de la machine](https://docs.ollama.com/faq) |
| `OLLAMA_MEM` | `8g` | Plafond de mémoire |

Contrôle de santé : `ollama list`. Il réussit avant la fin du téléchargement du modèle.

Remplacement envisagé : voir [CHOIX_ARCHITECTURE.md](../CHOIX_ARCHITECTURE.md#ollama-ou-llm-service-).
