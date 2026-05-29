#!/usr/bin/env bash

SERVICES=("marzban" "3xui" "nginx" "docker")

while true; do
    for svc in "${SERVICES[@]}"; do
        if systemctl is-enabled "${svc}" &>/dev/null 2>&1; then
            if ! systemctl is-active "${svc}" &>/dev/null; then
                systemctl start "${svc}" 2>/dev/null || true
                logger -t xray-infra-watchdog "Restarted service: ${svc}"
            fi
        fi
    done
    sleep 60
done
