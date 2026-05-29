# XRAY-INFRA — Production V2Ray/Xray Infrastructure

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)]()
[![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%2B-orange.svg)]()
[![Debian](https://img.shields.io/badge/Debian-11%2B-red.svg)]()

A production-grade, fully automated, modular infrastructure deployment system for V2Ray/Xray VPN on Linux VPS.

---

## Features

- Automatic OS detection (Ubuntu 22.04+, Debian 11+)
- Docker & Docker Compose installation
- BBR congestion control & TCP/UDP optimization
- UFW firewall auto-configuration
- Fail2ban & SSH hardening
- Automatic SSL via Let's Encrypt (auto-renewal)
- Nginx reverse proxy with HTTP/2 and security headers
- Panel selection: Marzban, 3X-UI, or Hiddify
- QR code & subscription link generation
- Structured logging & log rotation
- Systemd services with auto-restart
- Automated backup & restore
- Watchdog service for high availability

---

## Requirements

- A clean VPS running Ubuntu 22.04+, or Debian 11+
- Root access (or sudo)
- A domain name pointed to your VPS IP (A record)
- Open ports: 22, 80, 443, and your panel port (default 2053)

---

## Installation

### 1. Clone / Transfer

```bash
git clone https://github.com/PicoBaz/xray-infra.git
cd xray-infra
```

### 2. Run the installer

```bash
sudo bash install.sh
```

The installer will:
1. Detect your OS
2. Ask you to choose a panel (Marzban / 3X-UI / Hiddify)
3. Collect your domain and email
4. Run all installation phases automatically

---

## Accessing the Panel

After installation:

| Item        | Value                                  |
|-------------|----------------------------------------|
| Panel URL   | `https://your-domain.com:2053`         |
| Admin User  | Shown at the end of installation       |
| Admin Pass  | Shown at the end of installation       |
| Credentials | Saved to `.credentials` (chmod 600)    |

---

## Maintenance

### Backup

```bash
sudo bash scripts/maintenance/backup.sh create
sudo bash scripts/maintenance/backup.sh list
sudo bash scripts/maintenance/backup.sh restore /var/backups/xray-infra/backup-YYYYMMDD.tar.gz
```

### Update

```bash
sudo bash scripts/maintenance/update.sh
```

### Uninstall

```bash
sudo bash scripts/maintenance/uninstall.sh
```

---

## Troubleshooting

| Problem                | Solution                                                   |
|------------------------|------------------------------------------------------------|
| Panel not accessible   | Check `systemctl status marzban` / `docker ps`             |
| SSL certificate error  | Run `certbot renew` manually                               |
| Port blocked           | Check `ufw status` — add rule with `ufw allow PORT/tcp`    |
| Docker not starting    | Check `systemctl status docker`                            |
| Nginx errors           | Check `nginx -t` and `/var/log/nginx/error.log`            |

### View Logs

```bash
tail -f /var/log/xray/error.log
tail -f /var/log/nginx/xray-infra-error.log
journalctl -u marzban -f
```

---

## Security Recommendations

- Change the admin password immediately after first login
- Use SSH key authentication only (password auth is disabled by default)
- Keep the system updated: `sudo bash scripts/maintenance/update.sh`
- Do not expose the panel port in public DNS records
- Review Fail2ban logs: `fail2ban-client status sshd`
- Enable 2FA in the panel if supported

---

## Directory Structure

```
xray-infra/
├── install.sh                    # Main installer entry point
├── core/
│   ├── system/
│   │   ├── prerequisites.sh      # Package installation & Docker
│   │   └── performance.sh        # BBR, sysctl, limits
│   ├── network/
│   │   └── firewall.sh           # UFW configuration
│   └── security/
│       └── hardening.sh          # SSH, fail2ban, service hardening
├── services/
│   ├── certbot/ssl.sh            # Let's Encrypt SSL
│   └── nginx/reverse_proxy.sh    # Nginx reverse proxy
├── panel/
│   ├── marzban/install.sh
│   ├── 3xui/install.sh
│   └── hiddify/install.sh
├── docker/
│   └── docker-compose.full.yml
├── configs/
│   └── xray/config.json          # Xray base config (VMess, VLESS, Trojan)
├── scripts/
│   ├── maintenance/
│   │   ├── backup.sh
│   │   ├── update.sh
│   │   └── uninstall.sh
│   └── utils/
│       ├── systemd.sh
│       └── watchdog.sh
├── utils/
│   ├── helpers.sh
│   └── qrcode.sh
├── logs/
└── docs/
    ├── README.md
    └── README_FA.md
```

---


