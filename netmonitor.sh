
#!/usr/bin/env bash

# NetMonitor - Monitor de red para Linux

set -uo pipefail

VERSION="1.1"
REFRESH=2
INTERRUPTED=0

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/netmonitor"
LOG_FILE="$STATE_DIR/netmonitor.log"

# Colores
if [[ -t 1 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    CYAN='\033[0;36m'
    RESET='\033[0m'
else
    RED=''
    GREEN=''
    YELLOW=''
    CYAN=''
    RESET=''
fi

trap 'INTERRUPTED=1' INT
trap 'exit 0' TERM

# Funciones generales

init() {
    local cmd

    if (( BASH_VERSINFO[0] < 5 )); then
        printf 'Se requiere Bash 5 o superior.\n'
        exit 1
    fi

    for cmd in ss ip awk date ping; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            printf '%bFalta el comando: %s%b\n' "$RED" "$cmd" "$RESET"
            exit 1
        fi
    done

    if ! mkdir -p "$STATE_DIR"; then
        printf 'No se pudo crear el directorio de registros.\n'
        exit 1
    fi
}

pause() {
    printf '\n'
    read -r -p "Presiona ENTER para continuar..." _ || true
}

log_event() {
    printf '[%s] %s\n' "$(date '+%F %T')" "$*" >> "$LOG_FILE"
}

header() {
    clear

    printf '%b' "$CYAN"
    printf '%s\n' "======================================"
    printf '%s\n' "             NETMONITOR"
    printf '%s\n' "======================================"
    printf '%b' "$RESET"

    printf 'Version  : %s\n' "$VERSION"
    printf 'Equipo   : %s\n' "$(hostname)"
    printf 'Usuario  : %s\n' "$USER"
    printf 'Fecha    : %s\n\n' "$(date '+%d/%m/%Y %H:%M:%S')"
}

invalid_option() {
    printf '%bOpción inválida.%b\n' "$RED" "$RESET"
    sleep 1
}

# Conexiones

connections_menu() {
    local option

    while true; do
        header

        printf '%s\n' "===== CONEXIONES ====="
        printf '%s\n' \
            "1) Todas" \
            "2) TCP" \
            "3) UDP" \
            "4) IPv4" \
            "5) IPv6" \
            "0) Volver"

        read -r -p "Selecciona: " option || return

        case "$option" in
            1) ss -tunap ;;
            2) ss -tanp ;;
            3) ss -uanp ;;
            4) ss -4 -tunap ;;
            5) ss -6 -tunap ;;
            0) return ;;
            *) invalid_option; continue ;;
        esac

        pause
    done
}

# Puertos en escucha

ports_menu() {
    local option

    while true; do
        header

        printf '%s\n' "===== PUERTOS EN ESCUCHA ====="
        printf '%s\n' \
            "1) TCP" \
            "2) UDP" \
            "3) Todos" \
            "0) Volver"

        read -r -p "Selecciona: " option || return

        case "$option" in
            1) ss -ltnp ;;
            2) ss -lunp ;;
            3) ss -tulnp ;;
            0) return ;;
            *) invalid_option; continue ;;
        esac

        pause
    done
}

# Dispositivos de la red local

lan_devices() {
    header

    printf '%s\n' "===== RED LOCAL ====="

    printf '\n%s\n' "--- Interfaces ---"
    ip -br addr

    printf '\n%s\n' "--- Vecinos ARP/NDP ---"
    ip neigh show

    printf '\n%s\n' "--- Rutas ---"
    ip route

    log_event "Consulta de dispositivos de la LAN"
    pause
}

# Tráfico de una interfaz

traffic_monitor() {
    local iface
    local rx1 tx1 rx2 tx2
    local start end elapsed

    header

    printf '%s\n' "===== INTERFACES ====="
    ip -br link

    printf '\n'
    read -r -p "Interfaz: " iface || return

    if [[ ! "$iface" =~ ^[a-zA-Z0-9_.:-]+$ ]] ||
       [[ ! -d "/sys/class/net/$iface" ]]; then
        printf '%bInterfaz no válida.%b\n' "$RED" "$RESET"
        pause
        return
    fi

    INTERRUPTED=0
    log_event "Inicio de monitoreo: $iface"

    while (( ! INTERRUPTED )); do
        rx1=$(<"/sys/class/net/$iface/statistics/rx_bytes")
        tx1=$(<"/sys/class/net/$iface/statistics/tx_bytes")
        start=$(date +%s)

        sleep "$REFRESH" || true

        (( INTERRUPTED )) && break

        rx2=$(<"/sys/class/net/$iface/statistics/rx_bytes")
        tx2=$(<"/sys/class/net/$iface/statistics/tx_bytes")
        end=$(date +%s)

        elapsed=$((end - start))
        (( elapsed > 0 )) || elapsed=1

        clear

        printf '%b%s%b\n' "$CYAN" "===== TRÁFICO EN TIEMPO REAL =====" "$RESET"
        printf 'Interfaz: %s\n' "$iface"
        printf 'Actualización: %s segundos\n\n' "$elapsed"

        awk -v rx="$((rx2-rx1))" \
            -v tx="$((tx2-tx1))" \
            -v rx_total="$rx2" \
            -v tx_total="$tx2" \
            -v time="$elapsed" '
            BEGIN {
                printf "DESCARGA: %.2f KB/s\n", rx/time/1024
                printf "SUBIDA:   %.2f KB/s\n", tx/time/1024
                printf "\nTOTAL RECIBIDO: %.2f MB\n", rx_total/1048576
                printf "TOTAL ENVIADO:  %.2f MB\n", tx_total/1048576
            }'

        printf '\nPresiona Ctrl+C para volver al menú.\n'
    done

    log_event "Fin de monitoreo: $iface"
    INTERRUPTED=0
}

# Conexiones y procesos

process_monitor() {
    header

    printf '%s\n' "===== CONEXIONES POR PROCESO ====="
    ss -tunap

    printf '\n%s\n' "Nota: algunos procesos requieren privilegios para identificarse."

    pause
}

# Eventos de red

events_menu() {
    local option

    while true; do
        header

        printf '%s\n' "===== EVENTOS DE RED ====="
        printf '%s\n' \
            "1) Interfaces, direcciones y rutas" \
            "2) Vecinos ARP/NDP" \
            "3) Eventos del kernel" \
            "4) NetworkManager" \
            "5) Ver historial del monitor" \
            "0) Volver"

        read -r -p "Selecciona: " option || return

        case "$option" in
            1)
                log_event "Monitoreo de interfaces y rutas"
                ip -ts monitor all
                ;;
            2)
                log_event "Monitoreo ARP/NDP"
                ip -ts monitor neigh
                ;;
            3)
                if command -v journalctl >/dev/null 2>&1; then
                    journalctl -kf
                else
                    printf 'journalctl no está disponible.\n'
                    pause
                fi
                ;;
            4)
                if command -v systemctl >/dev/null 2>&1 &&
                   systemctl is-active --quiet NetworkManager; then
                    journalctl -fu NetworkManager
                else
                    printf 'NetworkManager no está activo.\n'
                    pause
                fi
                ;;
            5)
                if [[ -f "$LOG_FILE" ]]; then
                    tail -n 50 "$LOG_FILE"
                else
                    printf 'No hay registros todavía.\n'
                fi
                pause
                ;;
            0) return ;;
            *) invalid_option ;;
        esac

        INTERRUPTED=0
    done
}

# Información general de red

network_info() {
    header

    printf '%s\n' "===== INFORMACIÓN DE RED ====="

    printf '\n%s\n' "--- Interfaces ---"
    ip -br addr

    printf '\n%s\n' "--- Gateway ---"
    ip route show default

    printf '\n%s\n' "--- DNS ---"
    if [[ -r /etc/resolv.conf ]]; then
        grep -E '^(nameserver|search|domain)' /etc/resolv.conf ||
            printf 'Sin entradas DNS visibles.\n'
    fi

    printf '\n%s\n' "--- Estadísticas ---"
    ip -s link

    pause
}

# Diagnóstico de conectividad

network_diagnostic() {
    local gateway

    header

    printf '%s\n' "===== DIAGNÓSTICO ====="

    gateway=$(ip route show default | awk 'NR == 1 {print $3}')

    printf '\n%s\n' "--- Gateway ---"

    if [[ -n "$gateway" ]]; then
        ping -c 3 -W 2 "$gateway"
    else
        printf 'No se encontró gateway.\n'
    fi

    printf '\n%s\n' "--- Conectividad externa ---"
    ping -c 3 -W 2 1.1.1.1

    printf '\n%s\n' "--- Resolución DNS ---"

    if command -v getent >/dev/null 2>&1; then
        getent ahostsv4 google.com ||
            printf 'No se pudo resolver el dominio.\n'
    fi

    log_event "Diagnóstico de conectividad ejecutado"
    pause
}

# Monitor general

auto_monitor() {
    INTERRUPTED=0

    log_event "Inicio del monitor general"

    while (( ! INTERRUPTED )); do
        header

        printf '%s\n' "===== MONITOR GENERAL ====="

        printf '\n%s\n' "--- Resumen de sockets ---"
        ss -s

        printf '\n%s\n' "--- Interfaces ---"
        ip -s link

        printf '\n%s\n' "--- Puertos en escucha ---"
        ss -tuln

        printf '\nActualizando cada %s segundos.' "$REFRESH"
        printf '\nCtrl+C para volver al menú.\n'

        sleep "$REFRESH" || true
    done

    log_event "Fin del monitor general"
    INTERRUPTED=0
}

# Menú principal

main_menu() {
    local option

    while true; do
        header

        printf '%s\n' "============= MENÚ PRINCIPAL ============="
        printf '%s\n' \
            "1) Conexiones TCP/UDP" \
            "2) Puertos en escucha" \
            "3) Dispositivos de la LAN" \
            "4) Tráfico en tiempo real" \
            "5) Conexiones por proceso" \
            "6) Eventos de red" \
            "7) Información de red" \
            "8) Diagnóstico de conectividad" \
            "9) Monitor general" \
            "0) Salir"

        printf '%s\n' "==========================================="

        read -r -p "Selecciona una opción: " option || break

        case "$option" in
            1) connections_menu ;;
            2) ports_menu ;;
            3) lan_devices ;;
            4) traffic_monitor ;;
            5) process_monitor ;;
            6) events_menu ;;
            7) network_info ;;
            8) network_diagnostic ;;
            9) auto_monitor ;;
            0)
                log_event "NetMonitor cerrado"
                printf 'Cerrando NetMonitor...\n'
                return 0
                ;;
            *) invalid_option ;;
        esac
    done
}

# Inicio

init
main_menu
