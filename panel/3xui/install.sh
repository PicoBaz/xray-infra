#!/usr/bin/env bash

XUI_DIR="/opt/3xui"
XUI_COMPOSE="${XUI_DIR}/docker-compose.yml"

install_panel() {
    local domain="${1}"
    local panel_port="${2}"
    local admin_user="${3}"
    local admin_pass="${4}"

    log_info "Installing 3X-UI panel..."
    mkdir -p "${XUI_DIR}"

    _write_xui_compose "${panel_port}" "${admin_user}" "${admin_pass}"

    docker compose -f "${XUI_COMPOSE}" pull --quiet
    docker compose -f "${XUI_COMPOSE}" up -d

    _wait_for_panel "${panel_port}"
    setup_systemd_services_xui
    log_success "3X-UI panel installed and running"
}

_write_xui_compose() {
    local panel_port="${1}"
    local admin_user="${2}"
    local admin_pass="${3}"

    cat > "${XUI_COMPOSE}" << COMPOSE
version: "3.8"

services:
  3x-ui:
    image: ghcr.io/mhsanaei/3x-ui:latest
    restart: always
    network_mode: host
    volumes:
      - /etc/x-ui:/etc/x-ui
      - /etc/letsencrypt:/etc/letsencrypt:ro
      - /var/log/3xui:/var/log/3xui
    environment:
      - XRAY_VMESS_AEAD_FORCED=false
    ports:
      - "${panel_port}:${panel_port}"
COMPOSE
}

_wait_for_panel() {
    local port="${1}"
    local retries=30
    log_info "Waiting for 3X-UI to be ready..."
    for ((i=1; i<=retries; i++)); do
        if curl -sf "http://127.0.0.1:${port}" &>/dev/null; then
            log_success "Panel is ready"
            return 0
        fi
        sleep 3
    done
    log_warn "Panel health check timed out. It may still be starting."
}

setup_systemd_services_xui() {
    cat > /etc/systemd/system/3xui.service << SYSTEMD
[Unit]
Description=3X-UI VPN Panel
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=${XUI_DIR}
ExecStart=/usr/bin/docker compose up -d
ExecStop=/usr/bin/docker compose down
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
SYSTEMD
    systemctl daemon-reload
    systemctl enable 3xui
}
