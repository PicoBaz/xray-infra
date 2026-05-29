#!/usr/bin/env bash
set -euo pipefail

XRAY_INFRA_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "WARNING: This will remove all xray-infra components."
read -rp "Type 'yes' to confirm: " confirm
[[ "${confirm}" == "yes" ]] || { echo "Aborted."; exit 0; }

echo "Stopping services..."
systemctl stop marzban 2>/dev/null || true
systemctl stop 3xui 2>/dev/null || true
systemctl stop nginx 2>/dev/null || true

echo "Disabling services..."
systemctl disable marzban 2>/dev/null || true
systemctl disable 3xui 2>/dev/null || true

echo "Removing service files..."
rm -f /etc/systemd/system/marzban.service
rm -f /etc/systemd/system/3xui.service
systemctl daemon-reload

echo "Removing Docker containers..."
docker rm -f marzban 3x-ui xray nginx watchtower 2>/dev/null || true

echo "Removing directories..."
rm -rf /opt/marzban /opt/3xui /etc/xray

echo "Removing Nginx config..."
rm -f /etc/nginx/sites-available/xray-infra-*.conf
rm -f /etc/nginx/sites-enabled/xray-infra-*.conf
systemctl reload nginx 2>/dev/null || true

echo "Removing sysctl/limits tuning..."
rm -f /etc/sysctl.d/99-xray-infra.conf
rm -f /etc/security/limits.d/99-xray-infra.conf
sysctl --system &>/dev/null || true

echo ""
echo "Uninstallation complete. SSL certificates in /etc/letsencrypt are preserved."
echo "Remove manually with: certbot delete --cert-name <domain>"
