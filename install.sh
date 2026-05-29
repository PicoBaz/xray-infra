#!/usr/bin/env bash
set -euo pipefail

readonly XRAY_INFRA_VERSION="1.0.0"
readonly XRAY_INFRA_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOG_DIR="${XRAY_INFRA_ROOT}/logs"
readonly LOG_FILE="${LOG_DIR}/install-$(date +%Y%m%d-%H%M%S).log"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

log_info()    { local msg="[$(date '+%H:%M:%S')] [INFO]  $*"; echo -e "${BLUE}${msg}${RESET}"; echo "${msg}" >> "${LOG_FILE}"; }
log_success() { local msg="[$(date '+%H:%M:%S')] [OK]    $*"; echo -e "${GREEN}${msg}${RESET}"; echo "${msg}" >> "${LOG_FILE}"; }
log_warn()    { local msg="[$(date '+%H:%M:%S')] [WARN]  $*"; echo -e "${YELLOW}${msg}${RESET}"; echo "${msg}" >> "${LOG_FILE}"; }
log_error()   { local msg="[$(date '+%H:%M:%S')] [ERROR] $*"; echo -e "${RED}${msg}${RESET}" >&2; echo "${msg}" >> "${LOG_FILE}"; }
log_step()    { local msg="[$(date '+%H:%M:%S')] [STEP]  $*"; echo -e "\n${CYAN}${BOLD}==> ${msg}${RESET}"; echo "${msg}" >> "${LOG_FILE}"; }
die()         { log_error "$*"; exit 1; }

mkdir -p "${LOG_DIR}"

banner() {
cat << 'EOF'

  ╔═══════════════════════════════════════════════════════════════╗
  ║        XRAY-INFRA — Production VPN Infrastructure Setup       ║
  ║                     Version 1.0.0                             ║
  ╚═══════════════════════════════════════════════════════════════╝
EOF
}

check_root() {
    [[ "${EUID}" -eq 0 ]] || die "This installer must be run as root. Use: sudo bash install.sh"
}

detect_os() {
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        OS_ID="${ID}"
        OS_VERSION="${VERSION_ID}"
        OS_CODENAME="${VERSION_CODENAME:-unknown}"
    else
        die "Cannot detect OS. /etc/os-release not found."
    fi

    case "${OS_ID}" in
        ubuntu)
            [[ "${OS_VERSION}" == "22.04" || "${OS_VERSION}" == "24.04" ]] || \
                log_warn "Ubuntu ${OS_VERSION} is not officially tested. Proceeding anyway."
            PKG_MANAGER="apt-get"
            ;;
        debian)
            [[ "${OS_VERSION}" -ge 11 ]] 2>/dev/null || \
                log_warn "Debian ${OS_VERSION} is not officially tested. Proceeding anyway."
            PKG_MANAGER="apt-get"
            ;;
        *)
            die "Unsupported OS: ${OS_ID}. Supported: Ubuntu 22.04+, Debian 11+"
            ;;
    esac

    log_success "Detected OS: ${OS_ID} ${OS_VERSION} (${OS_CODENAME})"
    export OS_ID OS_VERSION OS_CODENAME PKG_MANAGER
}

load_modules() {
    local modules=(
        "${XRAY_INFRA_ROOT}/core/system/prerequisites.sh"
        "${XRAY_INFRA_ROOT}/core/system/performance.sh"
        "${XRAY_INFRA_ROOT}/core/network/firewall.sh"
        "${XRAY_INFRA_ROOT}/core/security/hardening.sh"
        "${XRAY_INFRA_ROOT}/services/certbot/ssl.sh"
        "${XRAY_INFRA_ROOT}/services/nginx/reverse_proxy.sh"
    )
    for mod in "${modules[@]}"; do
        [[ -f "${mod}" ]] || die "Module not found: ${mod}"
        source "${mod}"
        log_info "Loaded module: $(basename ${mod})"
    done
}

select_panel() {
    echo -e "\n${CYAN}${BOLD}Select panel to install:${RESET}"
    echo "  1) Marzban  — Modern Python/FastAPI panel (Recommended)"
    echo "  2) 3X-UI    — Feature-rich Xui fork"
    echo "  3) Hiddify  — Multi-protocol, multi-CDN"
    echo ""
    read -rp "Enter choice [1-3]: " panel_choice
    case "${panel_choice}" in
        1) PANEL_TYPE="marzban" ;;
        2) PANEL_TYPE="3xui" ;;
        3) PANEL_TYPE="hiddify" ;;
        *) log_warn "Invalid choice. Defaulting to Marzban."; PANEL_TYPE="marzban" ;;
    esac
    export PANEL_TYPE
    log_success "Panel selected: ${PANEL_TYPE}"
}

collect_config() {
    echo -e "\n${CYAN}${BOLD}Server Configuration${RESET}"

    read -rp "Enter your domain (e.g. vpn.example.com): " SERVER_DOMAIN
    [[ -n "${SERVER_DOMAIN}" ]] || die "Domain cannot be empty."

    read -rp "Enter admin email for SSL cert: " ADMIN_EMAIL
    [[ -n "${ADMIN_EMAIL}" ]] || die "Email cannot be empty."

    PANEL_PORT=2053
    read -rp "Panel port [default: ${PANEL_PORT}]: " input_port
    PANEL_PORT="${input_port:-${PANEL_PORT}}"

    ADMIN_USER="admin"
    ADMIN_PASS="$(openssl rand -base64 16 | tr -dc 'a-zA-Z0-9' | head -c 16)"

    export SERVER_DOMAIN ADMIN_EMAIL PANEL_PORT ADMIN_USER ADMIN_PASS
    log_success "Configuration collected"
}

run_installation() {
    log_step "Phase 1: System Prerequisites"
    install_prerequisites

    log_step "Phase 2: Performance Tuning"
    tune_performance

    log_step "Phase 3: Firewall Configuration"
    configure_firewall

    log_step "Phase 4: Security Hardening"
    harden_system

    log_step "Phase 5: Docker Installation"
    install_docker_stack

    log_step "Phase 6: SSL Certificate"
    obtain_ssl_certificate "${SERVER_DOMAIN}" "${ADMIN_EMAIL}"

    log_step "Phase 7: Reverse Proxy Setup"
    setup_reverse_proxy "${SERVER_DOMAIN}" "${PANEL_PORT}"

    log_step "Phase 8: Panel Installation"
    source "${XRAY_INFRA_ROOT}/panel/${PANEL_TYPE}/install.sh"
    install_panel "${SERVER_DOMAIN}" "${PANEL_PORT}" "${ADMIN_USER}" "${ADMIN_PASS}"

    log_step "Phase 9: Systemd Services"
    setup_systemd_services
}

show_summary() {
    local public_ip
    public_ip="$(curl -s4 ifconfig.me 2>/dev/null || echo 'unknown')"

    echo -e "\n${GREEN}${BOLD}"
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║                   INSTALLATION COMPLETE                       ║"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo -e "${RESET}"
    echo -e "  ${BOLD}Panel URL:${RESET}      https://${SERVER_DOMAIN}:${PANEL_PORT}"
    echo -e "  ${BOLD}Admin User:${RESET}     ${ADMIN_USER}"
    echo -e "  ${BOLD}Admin Pass:${RESET}     ${ADMIN_PASS}"
    echo -e "  ${BOLD}Server IP:${RESET}      ${public_ip}"
    echo -e "  ${BOLD}Panel Type:${RESET}     ${PANEL_TYPE}"
    echo -e "  ${BOLD}Log File:${RESET}       ${LOG_FILE}"
    echo -e "\n  ${YELLOW}⚠  Save the admin credentials above securely!${RESET}"
    echo -e "  ${CYAN}📖 Docs: ${XRAY_INFRA_ROOT}/docs/README.md${RESET}\n"

    echo "ADMIN_USER=${ADMIN_USER}" > "${XRAY_INFRA_ROOT}/.credentials"
    echo "ADMIN_PASS=${ADMIN_PASS}" >> "${XRAY_INFRA_ROOT}/.credentials"
    echo "SERVER_DOMAIN=${SERVER_DOMAIN}" >> "${XRAY_INFRA_ROOT}/.credentials"
    echo "PANEL_TYPE=${PANEL_TYPE}" >> "${XRAY_INFRA_ROOT}/.credentials"
    echo "PANEL_PORT=${PANEL_PORT}" >> "${XRAY_INFRA_ROOT}/.credentials"
    chmod 600 "${XRAY_INFRA_ROOT}/.credentials"
}

main() {
    banner
    check_root
    detect_os
    load_modules
    select_panel
    collect_config
    run_installation
    show_summary
}

main "$@"
