#!/usr/bin/env bash

setup_systemd_services() {
    _create_xray_log_service
    _create_watchdog_service
    systemctl daemon-reload
    log_success "Systemd services configured"
}

_create_xray_log_service() {
    mkdir -p /var/log/xray
    chmod 755 /var/log/xray

    cat > /etc/logrotate.d/xray-infra << 'LOGROTATE'
/var/log/xray/*.log /var/log/marzban/*.log /var/log/3xui/*.log {
    daily
    missingok
    rotate 7
    compress
    delaycompress
    notifempty
    copytruncate
}
LOGROTATE
}

_create_watchdog_service() {
    local xray_infra_root="${XRAY_INFRA_ROOT:-/opt/xray-infra}"

    cat > /etc/systemd/system/xray-infra-watchdog.service << SYSTEMD
[Unit]
Description=Xray-Infra Watchdog
After=network.target

[Service]
Type=simple
ExecStart=/bin/bash ${xray_infra_root}/scripts/utils/watchdog.sh
Restart=always
RestartSec=60

[Install]
WantedBy=multi-user.target
SYSTEMD

    systemctl enable xray-infra-watchdog 2>/dev/null || true
}
