#!/usr/bin/env bash
set -euo pipefail

XRAY_INFRA_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "${XRAY_INFRA_ROOT}/utils/helpers.sh"

update_all() {
    echo "Updating system packages..."
    apt-get update -qq && apt-get upgrade -y -qq

    echo "Updating Docker images..."
    if command -v docker &>/dev/null; then
        docker images --format "{{.Repository}}:{{.Tag}}" | \
            grep -v "<none>" | \
            xargs -I{} docker pull {} 2>/dev/null || true
    fi

    echo "Restarting services..."
    if systemctl is-active marzban &>/dev/null; then
        systemctl restart marzban
    fi
    if systemctl is-active 3xui &>/dev/null; then
        systemctl restart 3xui
    fi
    if systemctl is-active nginx &>/dev/null; then
        systemctl reload nginx
    fi

    echo "Update complete."
}

update_all
