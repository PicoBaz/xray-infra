#!/usr/bin/env bash

NGINX_CONF_DIR="/etc/nginx/sites-available"
NGINX_ENABLED_DIR="/etc/nginx/sites-enabled"
NGINX_CONF_TEMPLATE="${XRAY_INFRA_ROOT}/configs/nginx/panel.conf.template"

setup_reverse_proxy() {
    local domain="${1}"
    local panel_port="${2}"

    if ! command -v nginx &>/dev/null; then
        log_info "Installing Nginx..."
        ${PKG_MANAGER} install -y -qq nginx
    fi

    systemctl stop nginx 2>/dev/null || true
    _write_nginx_config "${domain}" "${panel_port}"
    _test_and_reload_nginx
    log_success "Reverse proxy configured for ${domain} -> :${panel_port}"
}

_write_nginx_config() {
    local domain="${1}"
    local panel_port="${2}"
    local conf_path="${NGINX_CONF_DIR}/xray-infra-${domain}.conf"

    local ssl_cert="/etc/letsencrypt/live/${domain}/fullchain.pem"
    local ssl_key="/etc/letsencrypt/live/${domain}/privkey.pem"

    cat > "${conf_path}" << NGINXCONF
server {
    listen 80;
    server_name ${domain};
    return 301 https://\$host\$request_uri;
}

server {
    listen 443 ssl http2;
    server_name ${domain};

    ssl_certificate     ${ssl_cert};
    ssl_certificate_key ${ssl_key};
    ssl_protocols       TLSv1.2 TLSv1.3;
    ssl_ciphers         ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384;
    ssl_prefer_server_ciphers off;
    ssl_session_cache   shared:SSL:10m;
    ssl_session_timeout 1d;

    add_header Strict-Transport-Security "max-age=63072000" always;
    add_header X-Frame-Options SAMEORIGIN;
    add_header X-Content-Type-Options nosniff;
    add_header X-XSS-Protection "1; mode=block";

    client_max_body_size 10M;

    location / {
        proxy_pass         http://127.0.0.1:${panel_port};
        proxy_http_version 1.1;
        proxy_set_header   Upgrade \$http_upgrade;
        proxy_set_header   Connection "upgrade";
        proxy_set_header   Host \$host;
        proxy_set_header   X-Real-IP \$remote_addr;
        proxy_set_header   X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto \$scheme;
        proxy_read_timeout 86400;
    }

    access_log /var/log/nginx/xray-infra-access.log;
    error_log  /var/log/nginx/xray-infra-error.log;
}
NGINXCONF

    rm -f "${NGINX_ENABLED_DIR}/default" 2>/dev/null || true
    ln -sf "${conf_path}" "${NGINX_ENABLED_DIR}/$(basename ${conf_path})"
}

_test_and_reload_nginx() {
    nginx -t || die "Nginx configuration test failed"
    systemctl enable nginx
    systemctl restart nginx
    log_success "Nginx started and enabled"
}
