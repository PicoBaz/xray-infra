#!/usr/bin/env bash

generate_uuid() {
    if command -v uuidgen &>/dev/null; then
        uuidgen | tr '[:upper:]' '[:lower:]'
    else
        cat /proc/sys/kernel/random/uuid
    fi
}

generate_password() {
    local length="${1:-24}"
    openssl rand -base64 48 | tr -dc 'a-zA-Z0-9!@#$%^&*' | head -c "${length}"
}

generate_short_id() {
    openssl rand -hex 8
}

get_public_ip() {
    curl -s4 --max-time 5 ifconfig.me 2>/dev/null || \
    curl -s4 --max-time 5 api.ipify.org 2>/dev/null || \
    echo "unknown"
}

check_port_open() {
    local port="${1}"
    local host="${2:-127.0.0.1}"
    timeout 2 bash -c "echo > /dev/tcp/${host}/${port}" 2>/dev/null
}

wait_for_service() {
    local name="${1}"
    local port="${2}"
    local max_wait="${3:-60}"
    local elapsed=0

    while ! check_port_open "${port}"; do
        if [[ ${elapsed} -ge ${max_wait} ]]; then
            return 1
        fi
        sleep 2
        ((elapsed+=2))
    done
    return 0
}

format_bytes() {
    local bytes="${1}"
    if ((bytes < 1024)); then
        echo "${bytes} B"
    elif ((bytes < 1048576)); then
        echo "$((bytes / 1024)) KB"
    elif ((bytes < 1073741824)); then
        echo "$((bytes / 1048576)) MB"
    else
        echo "$((bytes / 1073741824)) GB"
    fi
}

is_valid_domain() {
    local domain="${1}"
    [[ "${domain}" =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]
}

is_valid_email() {
    local email="${1}"
    [[ "${email}" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]
}
