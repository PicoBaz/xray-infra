#!/usr/bin/env bash

REQUIRED_CMDS=(curl wget git openssl ufw jq)
REQUIRED_PKGS=(curl wget git openssl ufw jq ca-certificates gnupg lsb-release apt-transport-https)

update_system() {
    log_info "Updating package lists..."
    DEBIAN_FRONTEND=noninteractive ${PKG_MANAGER} update -qq
    DEBIAN_FRONTEND=noninteractive ${PKG_MANAGER} upgrade -y -qq
    log_success "System updated"
}

install_prerequisites() {
    update_system

    log_info "Installing required packages..."
    DEBIAN_FRONTEND=noninteractive ${PKG_MANAGER} install -y -qq \
        "${REQUIRED_PKGS[@]}" \
        software-properties-common \
        net-tools \
        htop \
        unzip \
        tar \
        cron \
        logrotate \
        fail2ban

    for cmd in "${REQUIRED_CMDS[@]}"; do
        command -v "${cmd}" &>/dev/null || die "Required command not found after install: ${cmd}"
    done

    log_success "All prerequisites installed"
}

install_docker_stack() {
    if command -v docker &>/dev/null; then
        log_info "Docker already installed: $(docker --version)"
    else
        log_info "Installing Docker..."
        curl -fsSL https://get.docker.com | bash
        systemctl enable docker
        systemctl start docker
        log_success "Docker installed"
    fi

    if command -v docker &>/dev/null && docker compose version &>/dev/null 2>&1; then
        log_info "Docker Compose plugin already available"
    else
        log_info "Installing Docker Compose plugin..."
        DOCKER_COMPOSE_VERSION="$(curl -s https://api.github.com/repos/docker/compose/releases/latest | jq -r .tag_name)"
        mkdir -p /usr/local/lib/docker/cli-plugins
        curl -SL "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-linux-x86_64" \
            -o /usr/local/lib/docker/cli-plugins/docker-compose
        chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
        log_success "Docker Compose installed: ${DOCKER_COMPOSE_VERSION}"
    fi

    if command -v timedatectl &>/dev/null; then
        timedatectl set-ntp true
        log_success "NTP time sync enabled"
    fi
}
