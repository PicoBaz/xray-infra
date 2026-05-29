#!/usr/bin/env bash

MARZBAN_DIR="/opt/marzban"
MARZBAN_ENV="${MARZBAN_DIR}/.env"
MARZBAN_COMPOSE="${MARZBAN_DIR}/docker-compose.yml"

install_panel() {
    local domain="${1}"
    local panel_port="${2}"
    local admin_user="${3}"
    local admin_pass="${4}"

    log_info "Installing Marzban panel..."
    mkdir -p "${MARZBAN_DIR}"

    _write_marzban_env "${domain}" "${panel_port}" "${admin_user}" "${admin_pass}"
    _write_marzban_compose "${panel_port}"
    _write_marzban_xray_config "${domain}"

    docker compose -f "${MARZBAN_COMPOSE}" pull --quiet
    docker compose -f "${MARZBAN_COMPOSE}" up -d

    _wait_for_panel "${panel_port}"
    _create_admin_user "${admin_user}" "${admin_pass}" "${panel_port}"

    systemctl_enable_marzban
    log_success "Marzban panel installed and running"
}

_write_marzban_env() {
    local domain="${1}"
    local panel_port="${2}"
    local admin_user="${3}"
    local admin_pass="${4}"

    cat > "${MARZBAN_ENV}" << ENVFILE
SUDO_USERNAME=${admin_user}
SUDO_PASSWORD=${admin_pass}
UVICORN_HOST=0.0.0.0
UVICORN_PORT=${panel_port}
XRAY_JSON=/etc/xray/config.json
XRAY_SUBSCRIPTION_URL_PREFIX=https://${domain}
SQLALCHEMY_DATABASE_URL=sqlite:////var/lib/marzban/db.sqlite3
ENVFILE
    chmod 600 "${MARZBAN_ENV}"
}

_write_marzban_compose() {
    local panel_port="${1}"
    cat > "${MARZBAN_COMPOSE}" << COMPOSE
version: "3.8"

services:
  marzban:
    image: gozargah/marzban:latest
    restart: always
    env_file: .env
    network_mode: host
    volumes:
      - /var/lib/marzban:/var/lib/marzban
      - /etc/xray:/etc/xray:ro
      - /etc/letsencrypt:/etc/letsencrypt:ro
      - /var/log/marzban:/var/log/marzban
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:${panel_port}/api/health"]
      interval: 30s
      timeout: 10s
      retries: 3
COMPOSE
}

_write_marzban_xray_config() {
    local domain="${1}"
    mkdir -p /etc/xray
    local config_src="${XRAY_INFRA_ROOT}/configs/xray/config.json"
    [[ -f "${config_src}" ]] && cp "${config_src}" /etc/xray/config.json
}

_wait_for_panel() {
    local port="${1}"
    local retries=30
    log_info "Waiting for panel to be ready..."
    for ((i=1; i<=retries; i++)); do
        if curl -sf "http://127.0.0.1:${port}/api/health" &>/dev/null; then
            log_success "Panel is ready"
            return 0
        fi
        sleep 3
    done
    log_warn "Panel health check timed out. It may still be starting."
}

_create_admin_user() {
    local user="${1}"
    local pass="${2}"
    local port="${3}"
    log_info "Admin user configured via environment variables."
}

systemctl_enable_marzban() {
    cat > /etc/systemd/system/marzban.service << SYSTEMD
[Unit]
Description=Marzban VPN Panel
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=${MARZBAN_DIR}
ExecStart=/usr/bin/docker compose up -d
ExecStop=/usr/bin/docker compose down
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
SYSTEMD
    systemctl daemon-reload
    systemctl enable marzban
}
