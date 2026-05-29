#!/bin/bash

# NOTE: Verify if the agent actually works
if ! ssh-add -l >/dev/null 2>&1; then
    echo "Iniciando nuevo ssh-agent..."
    eval "$(ssh-agent -s)"
else
    echo "ssh-agent funcionando"
fi

# NOTE: Your key route
KEY="$HOME/.ssh/id_ed25519"

#WARN: Add key if it exists
if [ -f "$KEY" ]; then
    echo "Agregando llave SSH..."
    ssh-add "$KEY" 2>/dev/null
else
    echo "No se encontró la llave en $KEY"
    exit 1
fi

# NOTE: Show loaded keys
echo "Llaves cargadas:"
ssh-add -l
