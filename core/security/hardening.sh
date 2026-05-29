#!/usr/bin/env bash

SSHD_CONFIG="/etc/ssh/sshd_config"
FAIL2BAN_JAIL="/etc/fail2ban/jail.local"

harden_system() {
    _harden_ssh
    _configure_fail2ban
    _disable_unused_services
    log_success "System hardening complete"
}

_harden_ssh() {
    log_info "Hardening SSH configuration..."
    cp "${SSHD_CONFIG}" "${SSHD_CONFIG}.bak.$(date +%Y%m%d)"

    declare -A SSH_SETTINGS=(
        ["PermitRootLogin"]="prohibit-password"
        ["PasswordAuthentication"]="no"
        ["X11Forwarding"]="no"
        ["MaxAuthTries"]="3"
        ["ClientAliveInterval"]="300"
        ["ClientAliveCountMax"]="2"
        ["AllowTcpForwarding"]="yes"
        ["Protocol"]="2"
    )

    for key in "${!SSH_SETTINGS[@]}"; do
        local val="${SSH_SETTINGS[$key]}"
        if grep -q "^${key}" "${SSHD_CONFIG}"; then
            sed -i "s/^${key}.*/${key} ${val}/" "${SSHD_CONFIG}"
        else
            echo "${key} ${val}" >> "${SSHD_CONFIG}"
        fi
    done

    if systemctl is-active sshd &>/dev/null; then
        systemctl reload sshd || true
    fi
    log_success "SSH hardened"
}

_configure_fail2ban() {
    if ! command -v fail2ban-server &>/dev/null; then
        ${PKG_MANAGER} install -y -qq fail2ban
    fi

    cat > "${FAIL2BAN_JAIL}" << 'F2B'
[DEFAULT]
bantime  = 3600
findtime  = 600
maxretry = 5
backend = systemd

[sshd]
enabled = true
port = ssh
filter = sshd
maxretry = 3
bantime = 86400
F2B

    systemctl enable fail2ban
    systemctl restart fail2ban
    log_success "Fail2ban configured"
}

_disable_unused_services() {
    local unused_services=(avahi-daemon cups bluetooth ModemManager)
    for svc in "${unused_services[@]}"; do
        if systemctl is-active "${svc}" &>/dev/null; then
            systemctl stop "${svc}" &>/dev/null || true
            systemctl disable "${svc}" &>/dev/null || true
            log_info "Disabled service: ${svc}"
        fi
    done
}
