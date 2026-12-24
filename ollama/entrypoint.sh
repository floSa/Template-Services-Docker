#!/bin/sh
# Démarre le serveur Ollama puis s'assure que le modèle est là.
set -eu

MODELE="${OLLAMA_MODEL:-phi4-mini:latest}"

ollama serve &
OLLAMA_PID=$!
# `docker compose stop` arrête le serveur au lieu d'attendre qu'on le tue
trap 'kill "$OLLAMA_PID" 2>/dev/null' TERM INT

ATTENTE=0
until ollama list >/dev/null 2>&1; do
    ATTENTE=$((ATTENTE + 1))
    if [ "$ATTENTE" -ge 150 ]; then
        echo "Ollama n'a pas démarré en 5 minutes"
        exit 1
    fi
    sleep 2
done

# Pas de téléchargement si le modèle est déjà là : le service redémarre sans réseau.
if ollama show "$MODELE" >/dev/null 2>&1; then
    echo "Modèle $MODELE déjà présent"
elif ollama pull "$MODELE"; then
    echo "Modèle $MODELE téléchargé"
else
    echo "Téléchargement de $MODELE impossible : le serveur reste en marche sans lui"
fi

wait "$OLLAMA_PID"
