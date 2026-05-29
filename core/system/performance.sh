#!/usr/bin/env bash

SYSCTL_CONF="/etc/sysctl.d/99-xray-infra.conf"
LIMITS_CONF="/etc/security/limits.d/99-xray-infra.conf"

tune_performance() {
    _tune_bbr
    _tune_sysctl
    _tune_limits
    _apply_sysctl
}

_tune_bbr() {
    if modprobe tcp_bbr &>/dev/null && \
       sysctl net.ipv4.tcp_available_congestion_control 2>/dev/null | grep -q bbr; then
        log_info "Enabling BBR congestion control..."
        cat >> "${SYSCTL_CONF}" << 'SYSCTL'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
SYSCTL
        log_success "BBR enabled"
    else
        log_warn "BBR not available on this kernel. Skipping."
    fi
}

_tune_sysctl() {
    log_info "Applying sysctl performance tuning..."
    cat > "${SYSCTL_CONF}" << 'SYSCTL'
net.ipv4.tcp_fastopen = 3
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 15
net.ipv4.tcp_keepalive_time = 300
net.ipv4.tcp_keepalive_intvl = 15
net.ipv4.tcp_keepalive_probes = 5
net.ipv4.tcp_max_syn_backlog = 8192
net.ipv4.tcp_max_tw_buckets = 2000000
net.ipv4.ip_local_port_range = 10000 65000
net.core.somaxconn = 65535
net.core.netdev_max_backlog = 262144
net.core.rmem_max = 67108864
net.core.wmem_max = 67108864
net.ipv4.tcp_rmem = 4096 87380 67108864
net.ipv4.tcp_wmem = 4096 65536 67108864
net.ipv4.udp_rmem_min = 8192
net.ipv4.udp_wmem_min = 8192
fs.file-max = 1000000
vm.swappiness = 10
SYSCTL
    log_success "Sysctl tuning applied"
}

_tune_limits() {
    log_info "Setting file descriptor limits..."
    cat > "${LIMITS_CONF}" << 'LIMITS'
* soft nofile 1000000
* hard nofile 1000000
root soft nofile 1000000
root hard nofile 1000000
LIMITS

    if [[ -f /etc/systemd/system.conf ]]; then
        sed -i 's/^#DefaultLimitNOFILE.*/DefaultLimitNOFILE=1000000/' /etc/systemd/system.conf || true
        grep -q "DefaultLimitNOFILE" /etc/systemd/system.conf || \
            echo "DefaultLimitNOFILE=1000000" >> /etc/systemd/system.conf
    fi
    log_success "File descriptor limits configured"
}

_apply_sysctl() {
    sysctl -p "${SYSCTL_CONF}" &>/dev/null || true
    log_success "Sysctl settings applied"
}
