#!/usr/bin/env bash

SSL_DIR="/etc/letsencrypt/live"
WEBROOT_DIR="/var/www/certbot"

obtain_ssl_certificate() {
    local domain="${1}"
    local email="${2}"

    if ! command -v certbot &>/dev/null; then
        log_info "Installing Certbot..."
        ${PKG_MANAGER} install -y -qq certbot python3-certbot-nginx
    fi

    mkdir -p "${WEBROOT_DIR}"

    if [[ -d "${SSL_DIR}/${domain}" ]]; then
        log_info "SSL certificate already exists for ${domain}. Checking renewal..."
        certbot renew --quiet --non-interactive 2>/dev/null || true
        return 0
    fi

    log_info "Obtaining SSL certificate for ${domain}..."
    certbot certonly \
        --standalone \
        --non-interactive \
        --agree-tos \
        --email "${email}" \
        --domains "${domain}" \
        --preferred-challenges http \
        --http-01-port 80 || {
            log_warn "Certbot failed. Attempting webroot method..."
            certbot certonly \
                --webroot \
                --webroot-path "${WEBROOT_DIR}" \
                --non-interactive \
                --agree-tos \
                --email "${email}" \
                --domains "${domain}" || die "Failed to obtain SSL certificate for ${domain}"
        }

    log_success "SSL certificate obtained for ${domain}"
    _setup_auto_renewal
}

_setup_auto_renewal() {
    local cron_entry="0 3 * * * /usr/bin/certbot renew --quiet --post-hook 'systemctl reload nginx 2>/dev/null || true'"
    (crontab -l 2>/dev/null | grep -v "certbot renew"; echo "${cron_entry}") | crontab -
    log_success "Auto-renewal cron configured"
}

get_cert_path() {
    local domain="${1}"
    local type="${2:-fullchain}"
    echo "${SSL_DIR}/${domain}/${type}.pem"
}

check_cert_expiry() {
    local domain="${1}"
    local cert_file="${SSL_DIR}/${domain}/fullchain.pem"
    [[ -f "${cert_file}" ]] || { echo "MISSING"; return; }
    local expiry
    expiry="$(openssl x509 -enddate -noout -in "${cert_file}" | cut -d= -f2)"
    echo "${expiry}"
}
