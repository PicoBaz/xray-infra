#!/usr/bin/env bash

ALLOWED_TCP_PORTS=(22 80 443 8080 8443 2053 2083 2087 2096)
ALLOWED_UDP_PORTS=(443 8443)

configure_firewall() {
    if ! command -v ufw &>/dev/null; then
        ${PKG_MANAGER} install -y -qq ufw
    fi

    ufw --force reset
    ufw default deny incoming
    ufw default allow outgoing

    for port in "${ALLOWED_TCP_PORTS[@]}"; do
        ufw allow "${port}/tcp" &>/dev/null
    done

    for port in "${ALLOWED_UDP_PORTS[@]}"; do
        ufw allow "${port}/udp" &>/dev/null
    done

    if [[ -n "${PANEL_PORT:-}" ]]; then
        ufw allow "${PANEL_PORT}/tcp" &>/dev/null
    fi

    ufw --force enable
    log_success "Firewall configured and enabled"
}

add_firewall_rule() {
    local port="${1}"
    local proto="${2:-tcp}"
    ufw allow "${port}/${proto}" &>/dev/null
    log_info "Firewall rule added: ${port}/${proto}"
}

remove_firewall_rule() {
    local port="${1}"
    local proto="${2:-tcp}"
    ufw delete allow "${port}/${proto}" &>/dev/null
    log_info "Firewall rule removed: ${port}/${proto}"
}
