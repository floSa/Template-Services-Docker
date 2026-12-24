# Sécurité

Modèle de développement local. Il n'est pas durci pour être exposé.

## 1. Ce qui est en place

| Point | État |
|---|---|
| Ports publiés sur `127.0.0.1` seulement | ✅ |
| Mots de passe obligatoires, aucun par défaut | ✅ |
| `.env`, données et sauvegardes hors de git | ✅ |
| Mots de passe masqués dans la page Streamlit | ✅ |
| Versions figées | ✅ |

---

## 2. Ce qui ne l'est pas

| Risque | Détail |
|---|---|
| **Anciens secrets dans l'historique** | Le dépôt est public et a suivi `.env` et `minio/data/` : leurs valeurs restent lisibles dans les anciens commits. Ne jamais les réutiliser |
| Comptes administrateur partout | Les applications se connectent avec le compte root de chaque base |
| Secrets partagés | `miniconda` et `streamlit` reçoivent tout `.env` |
| Ollama sans authentification | Tout programme de la machine peut l'appeler |
| Conteneurs en root | Images `streamlit` et Python sans utilisateur dédié |
| Pas de chiffrement | HTTP en clair |

`BIND_ADDR=0.0.0.0` ouvre les bases, le stockage et Ollama à tout le réseau : à ne pas faire
sans mandataire et authentification.

---

## 3. Mots de passe

Générer avec `openssl rand -hex 16`. Changer un mot de passe dans `.env` **ne change pas**
celui d'une base déjà initialisée : le faire dans la base, ou repartir d'un volume vide après
[sauvegarde](STORAGE.md).
