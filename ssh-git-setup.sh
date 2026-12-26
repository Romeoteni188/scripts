
#!/usr/bin/env bash

# Configura SSH y firma de commits para GitHub.

set -uo pipefail

SSH_DIR="$HOME/.ssh"
PRIVATE_KEY="$SSH_DIR/id_ed25519"
PUBLIC_KEY="$SSH_DIR/id_ed25519.pub"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

success() {
    printf "${GREEN}[OK]${RESET} %s\n" "$1"
}

warning() {
    printf "${YELLOW}[AVISO]${RESET} %s\n" "$1"
}

error() {
    printf "${RED}[ERROR]${RESET} %s\n" "$1"
}

printf "${CYAN}====================================\n"
printf "       SSH + GITHUB SETUP\n"
printf "====================================${RESET}\n\n"

read -r -p "Correo verificado en GitHub: " EMAIL

if [[ ! "$EMAIL" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ ]]; then
    error "Correo no válido."
    exit 1
fi

# Comprobar archivos de la clave.

if [[ -f "$PRIVATE_KEY" && -f "$PUBLIC_KEY" ]]; then
    success "Clave Ed25519 encontrada."
else
    warning "No se encontró la clave Ed25519."

    read -r -p "¿Deseas generar una nueva? (s/N): " ANSWER

    if [[ "$ANSWER" =~ ^[sS]$ ]]; then
        mkdir -p "$SSH_DIR"
        chmod 700 "$SSH_DIR"

        ssh-keygen -t ed25519 -C "$EMAIL" -f "$PRIVATE_KEY" || {
            error "No se pudo generar la clave."
            exit 1
        }

        success "Clave generada."
        warning "Debes registrar la clave pública en GitHub."
        printf "\n"
        cat "$PUBLIC_KEY"
        exit 0
    else
        error "No se puede configurar la firma sin una clave."
        exit 1
    fi
fi

# Configurar permisos.

chmod 700 "$SSH_DIR"
chmod 600 "$PRIVATE_KEY"
chmod 644 "$PUBLIC_KEY"

# Configurar agente SSH.

if [[ -z "${SSH_AUTH_SOCK:-}" ]]; then
    warning "No se detectó un agente SSH activo."
else
    if ssh-add -l 2>/dev/null | grep -Fq "$(ssh-keygen -lf "$PUBLIC_KEY" | awk '{print $2}')"; then
        success "Clave cargada en ssh-agent."
    else
        warning "La clave no está cargada en ssh-agent."
        ssh-add "$PRIVATE_KEY" && success "Clave cargada correctamente." ||
            warning "No se pudo cargar la clave."
    fi
fi

# Configurar Git.

git config --global user.email "$EMAIL"
git config --global gpg.format ssh
git config --global user.signingkey "$PUBLIC_KEY"
git config --global commit.gpgsign true

success "Configuración de Git actualizada."

# Comprobar conexión con GitHub.

printf "\n${CYAN}--- Autenticación GitHub ---${RESET}\n"

if ssh -T -o BatchMode=yes -o ConnectTimeout=5 git@github.com 2>&1 |
    grep -q "successfully authenticated"; then
    success "GitHub reconoce tu clave SSH."
else
    warning "No se pudo confirmar la autenticación SSH."
    warning "Comprueba que la clave pública esté registrada en GitHub."
fi

# Comprobar configuración de firma.

printf "\n${CYAN}--- Verificación de Git ---${RESET}\n"

printf "Correo: %s\n" "$(git config --global user.email)"
printf "Formato: %s\n" "$(git config --global gpg.format)"
printf "Clave: %s\n" "$(git config --global user.signingkey)"
printf "Firma automática: %s\n" "$(git config --global commit.gpgsign)"

success "Configuración finalizada."
printf "\n"
