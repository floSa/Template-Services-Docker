# streamlit

Page de vérification, image construite depuis [streamlit/](../../streamlit/), conteneur
`streamlit_app`, http://localhost:8501.

| Section | Ce qu'elle fait |
|---|---|
| Accueil | Liste les réglages reçus, mots de passe masqués |
| PostgreSQL, MongoDB | Insère une ligne, affiche les cinq dernières |
| Ollama | Liste les modèles, envoie une question |
| MinIO | Affiche les trois dernières images, envoie un fichier |

Le code est monté dans le conteneur : une modification de `app.py` se voit au rechargement.
Les bibliothèques sont figées dans [requirements.txt](../../streamlit/requirements.txt).

Contrôle de santé : `GET /_stcore/health`.
