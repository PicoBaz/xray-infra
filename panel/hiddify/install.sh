#!/usr/bin/env bash

HIDDIFY_DIR="/opt/hiddify-manager"

install_panel() {
    local domain="${1}"
    local panel_port="${2}"
    local admin_user="${3}"
    local admin_pass="${4}"

    log_info "Installing Hiddify panel..."

    if [[ ! -d "${HIDDIFY_DIR}" ]]; then
        git clone --depth=1 https://github.com/hiddify/hiddify-manager.git "${HIDDIFY_DIR}" || \
            die "Failed to clone Hiddify repository"
    fi

    cd "${HIDDIFY_DIR}"

    if [[ -f "install.sh" ]]; then
        bash install.sh || die "Hiddify installation failed"
    fi

    log_success "Hiddify panel installed"
}
