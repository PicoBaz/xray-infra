#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/utils/helpers.sh"

BACKUP_DIR="/var/backups/xray-infra"
RETENTION_DAYS=7

BACKUP_PATHS=(
    "/etc/xray"
    "/opt/marzban"
    "/etc/nginx/sites-available"
    "/etc/letsencrypt"
)

create_backup() {
    local timestamp
    timestamp="$(date +%Y%m%d-%H%M%S)"
    local backup_file="${BACKUP_DIR}/backup-${timestamp}.tar.gz"

    mkdir -p "${BACKUP_DIR}"
    chmod 700 "${BACKUP_DIR}"

    local existing_paths=()
    for path in "${BACKUP_PATHS[@]}"; do
        [[ -e "${path}" ]] && existing_paths+=("${path}")
    done

    tar -czf "${backup_file}" "${existing_paths[@]}" 2>/dev/null || true
    chmod 600 "${backup_file}"

    echo "${backup_file}"
}

cleanup_old_backups() {
    find "${BACKUP_DIR}" -name "backup-*.tar.gz" -mtime "+${RETENTION_DAYS}" -delete 2>/dev/null || true
}

restore_backup() {
    local backup_file="${1}"
    [[ -f "${backup_file}" ]] || { echo "Backup not found: ${backup_file}"; exit 1; }
    tar -xzf "${backup_file}" -C /
}

main() {
    case "${1:-create}" in
        create)  create_backup; cleanup_old_backups ;;
        restore) restore_backup "${2:-}" ;;
        list)    ls -lh "${BACKUP_DIR}/" 2>/dev/null || echo "No backups found" ;;
        *)       echo "Usage: backup.sh [create|restore <file>|list]" ;;
    esac
}

main "$@"
