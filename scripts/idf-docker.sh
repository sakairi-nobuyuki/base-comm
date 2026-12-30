#!/usr/bin/env bash
set -euo pipefail
# Call from any directory; uses official Espressif ESP-IDF Docker image.
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
image="${IDF_IMAGE:-espressif/idf:v5.5.2}"
command="${1:-build}"
if (($# > 0)); then shift; fi
args=(--rm -v "$root/firmware/esp32c3:/project" -w /project)
if [[ "$command" == "monitor" || "$command" == "flash-monitor" ]]; then
    args+=(-it)
fi
if [[ "$command" == "flash" || "$command" == "monitor" || "$command" == "flash-monitor" ]]; then
    port="${ESP_PORT:-/dev/ttyACM0}"
    if [[ ! -e "$port" ]]; then
        echo "Serial port $port not found. Set ESP_PORT=/dev/ttyUSB0 or /dev/esp32" >&2
        exit 1
    fi
    # Resolve symlinks so Docker receives the physical device.
    real_port="$(readlink -f -- "$port")"
#    args+=(--device "$real_port:/dev/esp32")
    args+=(
    --device "$real_port:/dev/esp32"
    --group-add "$(stat -c '%g' "$real_port")"
)
    # Use current user to avoid root-owned build artifacts.
    args+=(-u "$(id -u):$(id -g)" -e HOME=/tmp)
    case "$command" in
        flash) set -- -p /dev/esp32 flash "$@" ;;
        monitor) set -- -p /dev/esp32 monitor "$@" ;;
        flash-monitor) set -- -p /dev/esp32 flash monitor "$@" ;;
    esac
else
    args+=(-u "$(id -u):$(id -g)" -e HOME=/tmp)
    case "$command" in
        build) set -- build "$@" ;;
        set-target) set -- set-target esp32c3 "$@" ;;
        *) echo "Usage: $0 {set-target|build|flash|monitor|flash-monitor}" >&2; exit 2 ;;
    esac
fi
exec docker run "${args[@]}" "$image" idf.py "$@"
