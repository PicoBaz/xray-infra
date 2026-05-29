<div align="center">

```
 ██╗  ██╗██████╗  █████╗ ██╗   ██╗    ██╗███╗   ██╗███████╗██████╗  █████╗
 ╚██╗██╔╝██╔══██╗██╔══██╗╚██╗ ██╔╝    ██║████╗  ██║██╔════╝██╔══██╗██╔══██╗
  ╚███╔╝ ██████╔╝███████║ ╚████╔╝     ██║██╔██╗ ██║█████╗  ██████╔╝███████║
  ██╔██╗ ██╔══██╗██╔══██║  ╚██╔╝      ██║██║╚██╗██║██╔══╝  ██╔══██╗██╔══██║
 ██╔╝ ██╗██║  ██║██║  ██║   ██║       ██║██║ ╚████║██║     ██║  ██║██║  ██║
 ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝       ╚═╝╚═╝  ╚═══╝╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝
```

**Production-Grade V2Ray/Xray Infrastructure — One-Command Deployment**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)]()
[![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%2B-E95420?logo=ubuntu&logoColor=white)](https://ubuntu.com)
[![Debian](https://img.shields.io/badge/Debian-11%2B-A81D33?logo=debian&logoColor=white)](https://debian.org)
[![Docker](https://img.shields.io/badge/Docker-required-2496ED?logo=docker&logoColor=white)](https://docker.com)
[![GitHub](https://img.shields.io/badge/GitHub-PicoBaz-181717?logo=github)](https://github.com/PicoBaz)
[![Telegram](https://img.shields.io/badge/Telegram-PicoBaz-2CA5E0?logo=telegram)](https://t.me/PicoBaz)

A fully automated, modular, self-hosted VPN infrastructure deployment system built on top of V2Ray/Xray.  
Run **one command** on a clean VPS and walk away with a production-ready panel — SSL, reverse proxy, firewall, BBR, and performance tuning all handled for you.

</div>

---

## Table of Contents

- [Quick Start](#quick-start)
- [Requirements](#requirements)
- [Installation — Step by Step](#installation--step-by-step)
    - [Phase 1 — Prerequisites](#phase-1--prerequisites)
    - [Phase 2 — Performance Tuning](#phase-2--performance-tuning)
    - [Phase 3 — Firewall](#phase-3--firewall)
    - [Phase 4 — Security Hardening](#phase-4--security-hardening)
    - [Phase 5 — Docker Stack](#phase-5--docker-stack)
    - [Phase 6 — SSL Certificate](#phase-6--ssl-certificate)
    - [Phase 7 — Reverse Proxy](#phase-7--reverse-proxy)
    - [Phase 8 — Panel](#phase-8--panel)
    - [Phase 9 — Systemd Services](#phase-9--systemd-services)
- [Panel Options](#panel-options)
- [After Installation](#after-installation)
- [Management CLI](#management-cli)
- [Project Structure](#project-structure)
- [Maintenance](#maintenance)
- [Troubleshooting](#troubleshooting)
- [Security Recommendations](#security-recommendations)
- [Support](#support)
- [License](#license)

---

## Quick Start

```bash
sudo bash <(curl -sL https://raw.githubusercontent.com/PicoBaz/xray-infra/main/install.sh)
```

Or via git clone:

```bash
git clone https://github.com/PicoBaz/xray-infra.git
cd xray-infra
sudo bash install.sh
```

> **Note:** Root access is required. The script will refuse to run as a non-root user.

---

## Requirements

| Item | Requirement |
|------|-------------|
| OS | Ubuntu 22.04 / 24.04 or Debian 11 / 12 |
| Access | Root (`sudo`) |
| RAM | Minimum 512 MB (1 GB+ recommended) |
| Disk | Minimum 5 GB free |
| Domain | An A record pointing to your server's IP |
| Ports | 22, 80, 443 must be reachable from outside |

> **DNS must be configured before running the installer.** The SSL step will fail if your domain does not resolve to the server's public IP.

---

## Installation — Step by Step

Run the installer and follow the prompts. Below is a detailed breakdown of every interactive prompt and output you will see.

### Phase 1 — Prerequisites

**What happens:** System packages are updated, then all required dependencies are installed. Docker and Docker Compose are installed if not already present. NTP time synchronization is enabled.

**No input required.** You will see output like:

```
[HH:MM:SS] [INFO]  Updating package lists...
[HH:MM:SS] [OK]    System updated
[HH:MM:SS] [INFO]  Installing required packages...
[HH:MM:SS] [OK]    Prerequisites installed
[HH:MM:SS] [INFO]  Installing Docker...
[HH:MM:SS] [OK]    Docker installed: 26.x.x
[HH:MM:SS] [OK]    Docker Compose installed: v2.x.x
[HH:MM:SS] [OK]    NTP time sync enabled
```

---

### Phase 2 — Performance Tuning

**What happens:** The kernel is tuned for high-throughput proxy workloads. BBR congestion control is enabled if the kernel supports it. TCP/UDP buffer sizes, connection limits, and file descriptor limits are raised to production-grade values.

**No input required.** Output example:

```
[HH:MM:SS] [OK]    BBR congestion control enabled
[HH:MM:SS] [OK]    Sysctl tuning applied
[HH:MM:SS] [OK]    File descriptor limits configured (1,000,000)
[HH:MM:SS] [OK]    Performance tuning complete
```

> If the kernel does not support BBR, you will see `[WARN] BBR unavailable on this kernel — skipping`. This is not a failure.

---

### Phase 3 — Firewall

**What happens:** UFW is reset to a clean deny-all incoming state, then the following ports are opened:

| Protocol | Ports opened |
|----------|-------------|
| TCP | 22, 80, 443, 2053, 2083, 2087, 2096, 8080, 8443 |
| UDP | 443, 8443 |
| TCP | Your chosen panel port (e.g. 2053) |

**No input required.** Output example:

```
[HH:MM:SS] [OK]    Firewall enabled — ports: 22 80 443 ... (TCP), 443 8443 (UDP)
```

---

### Phase 4 — Security Hardening

**What happens:** SSH is hardened (root login restricted to key-only, password auth disabled, max 3 auth retries). Fail2ban is configured with a 24-hour ban after 3 failed SSH attempts. Unused system services (Bluetooth, CUPS, Avahi) are disabled.

**No input required.** Output example:

```
[HH:MM:SS] [OK]    SSH hardened
[HH:MM:SS] [OK]    Fail2ban configured (SSH: 3 retries, 24h ban)
[HH:MM:SS] [INFO]  Disabled unused service: avahi-daemon
[HH:MM:SS] [OK]    System hardening complete
```

> **Important:** After this phase, SSH password login is disabled. Make sure you have an SSH key configured before running the installer, or you risk being locked out.

---

### Phase 5 — Docker Stack

**What happens:** If Docker is not yet installed, it is installed here via the official Docker convenience script. The Docker Compose plugin is also verified.

**No input required.**

---

### Phase 6 — SSL Certificate

**What happens:** A Let's Encrypt TLS certificate is obtained for your domain using Certbot. A cron job is created to auto-renew it daily at 03:00.

**No input required** (domain and email were collected at the start).

Output example:

```
[HH:MM:SS] [INFO]  Requesting SSL certificate for vpn.example.com...
[HH:MM:SS] [OK]    SSL certificate issued for vpn.example.com
[HH:MM:SS] [OK]    Auto-renewal scheduled (daily 03:00)
```

> **Failure scenario:** If Certbot cannot complete the HTTP-01 challenge, the installer falls back to the webroot method. If both fail, a clear error is shown:
> ```
> [ERROR] Failed to obtain SSL certificate for vpn.example.com.
>         Ensure DNS A record points here and port 80 is open.
> ```

---

### Phase 7 — Reverse Proxy

**What happens:** Nginx is installed and configured as a reverse proxy in front of the panel. All HTTP traffic is redirected to HTTPS. TLS 1.2 and 1.3 are enforced. Security headers (HSTS, X-Frame-Options, CSP) are applied.

**No input required.** Output example:

```
[HH:MM:SS] [OK]    Reverse proxy active: https://vpn.example.com → :2053
```

---

### Phase 8 — Panel

This is the **main interactive phase** — it runs before all other phases when the installer starts.

#### Panel Selection Prompt

```
  Select panel to install:
  1) Marzban   — Python/FastAPI, modern API, recommended
  2) 3X-UI     — Feature-rich fork, web-based config editor
  3) Hiddify   — Multi-protocol, multi-CDN, auto-config

  Choice [1-3, default=1]:
```

**Type a number (1, 2, or 3) and press Enter.** If you press Enter without input, Marzban is selected.

#### Domain Prompt

```
  Domain (e.g. vpn.example.com):
```

Enter your full domain name. Example: `vpn.example.com`

Validation is applied — the installer will reject invalid formats and ask again:

```
  [WARN]  Invalid domain format. Try again.
  Domain (e.g. vpn.example.com):
```

#### Email Prompt

```
  Admin email (for SSL cert):
```

Enter a valid email address. This is used only for Let's Encrypt expiry notifications.

#### Panel Port Prompt

```
  Panel port [default: 2053]:
```

Press Enter to accept the default `2053`, or type a custom port number. The port is automatically added to the firewall.

**No password prompt — the admin password is auto-generated** (20 random alphanumeric characters) and shown at the end.

---

### Phase 9 — Systemd Services

**What happens:** Log rotation is configured for all Xray and panel log files (14-day retention). A watchdog systemd service is registered that monitors all services and auto-restarts any that go down.

**No input required.** Output example:

```
[HH:MM:SS] [INFO]  Log rotation configured (14 days)
[HH:MM:SS] [INFO]  Watchdog service registered
[HH:MM:SS] [OK]    Systemd services configured
```

---

## Installation Complete — Final Output

When all phases succeed, the installer prints a summary:

```
╔══════════════════════════════════════════════════════════╗
║              ✓  INSTALLATION COMPLETE                    ║
╚══════════════════════════════════════════════════════════╝

  Panel URL   :  https://vpn.example.com:2053
  Admin User  :  admin
  Admin Pass  :  Xk9mR2vTpL4nQw8Z
  Server IP   :  203.0.113.42
  Panel Type  :  marzban
  Log File    :  /opt/xray-infra/logs/install-20260101-143022.log
  Credentials :  /opt/xray-infra/.credentials  (chmod 600)

  ⚠  Save credentials above — they will not be shown again!

  Management commands:
    xray-infra status   — check all services
    xray-infra update   — update everything
    xray-infra backup   — create backup
    xray-infra logs     — view live logs
```

> Credentials are also saved to `/opt/xray-infra/.credentials` with `chmod 600`. Only root can read this file.

---

## Panel Options

### Marzban *(Recommended)*

- Clean web UI and REST API
- Per-user traffic limits and expiry
- Subscription link + QR code generation built in
- Supports VMess, VLESS, Trojan, Shadowsocks, WireGuard
- Docker-based, restarts automatically

### 3X-UI

- Web-based inbound config editor (add protocols without editing JSON)
- Real-time traffic statistics per client
- Built-in Xray config management
- Supports all major protocols

### Hiddify

- Designed for large-scale deployments
- Multi-CDN and anti-censorship features
- Auto-generates configs for multiple client apps
- Admin and user portals are separate

---

## After Installation

Open your browser and navigate to:

```
https://your-domain.com:2053
```

Log in with the credentials printed at the end of installation.

**First steps inside the panel:**

1. Change the admin password immediately
2. Create your first inbound (protocol, port, transport)
3. Add a user / client
4. Generate a subscription link or QR code for the client
5. Import the link or scan the QR code in your client app (v2rayNG, Hiddify, Shadowrocket, etc.)

---

## Management CLI

After installation, `xray-infra` is available as a system-wide command:

```bash
xray-infra status        # Health overview of all services
xray-infra info          # Show panel URL and credentials
xray-infra logs xray     # Tail Xray error log
xray-infra logs nginx    # Tail Nginx error log
xray-infra logs marzban  # Tail Marzban journal
xray-infra restart       # Restart all services
xray-infra restart nginx # Restart a specific service
xray-infra backup        # Create a timestamped backup
xray-infra update        # Update packages + pull new Docker images
xray-infra uninstall     # Guided complete removal
xray-infra help          # Show all commands
```

### `xray-infra status` output example

```
  XRAY-INFRA STATUS

  ● docker
  ● nginx
  ● marzban
  ● xray-infra-watchdog

  Panel: https://vpn.example.com:2053
```

---

## Project Structure

```
xray-infra/
├── install.sh                      ← single entry point for users
├── installer/
│   └── xray-infra-cli.sh           ← management CLI
├── core/
│   ├── system/
│   │   ├── prerequisites.sh        ← packages, Docker, NTP
│   │   └── performance.sh          ← BBR, sysctl, ulimits
│   ├── network/
│   │   └── firewall.sh             ← UFW configuration
│   └── security/
│       └── hardening.sh            ← SSH, fail2ban, service cleanup
├── services/
│   ├── certbot/
│   │   └── ssl.sh                  ← Let's Encrypt + auto-renewal
│   └── nginx/
│       └── reverse_proxy.sh        ← Nginx with TLS 1.3 + security headers
├── panel/
│   ├── marzban/install.sh
│   ├── 3xui/install.sh
│   └── hiddify/install.sh
├── configs/
│   └── xray/config.json            ← VMess · VLESS · Trojan · gRPC base config
├── docker/
│   └── docker-compose.full.yml     ← optional full stack with Watchtower
├── scripts/
│   ├── maintenance/
│   │   ├── backup.sh               ← create / restore / list / cleanup
│   │   ├── update.sh               ← system + Docker image updates
│   │   └── uninstall.sh            ← guided clean removal
│   └── utils/
│       ├── systemd.sh              ← logrotate + watchdog registration
│       └── watchdog.sh             ← auto-restart crashed services
├── utils/
│   ├── helpers.sh                  ← UUID, password, IP, validation helpers
│   └── qrcode.sh                   ← terminal QR code renderer
├── logs/                           ← install logs (auto-created)
└── docs/
    ├── README.md
    ├── README_FA.md
    └── README_AR.md
```

---

## Maintenance

### Backup

```bash
xray-infra backup            # create a new backup
xray-infra backup list       # list existing backups
xray-infra backup restore /var/backups/xray-infra/backup-20260101-120000.tar.gz
```

Backups are stored in `/var/backups/xray-infra/` and retained for 7 days.

What is backed up:
- `/etc/xray` — Xray config
- `/opt/marzban` or `/opt/3xui` — panel data and environment
- `/etc/nginx/sites-available` — Nginx config
- `/etc/letsencrypt/renewal` — cert renewal configs
- `/opt/xray-infra/.credentials` — admin credentials

### Update

```bash
xray-infra update
```

This updates system packages, pulls the latest Docker images, and restarts services with zero downtime.

### Uninstall

```bash
xray-infra uninstall
```

You will be asked to type `yes` to confirm. The uninstaller removes all containers, configs, systemd units, and tuning. SSL certificates in `/etc/letsencrypt` are **preserved** and must be removed manually if desired.

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|-------------|-----|
| Panel not accessible after install | Container still starting | Wait 30–60s, then `xray-infra status` |
| SSL certificate error in browser | Cert not issued or expired | `certbot renew --force-renewal` |
| Port 2053 unreachable | Firewall or upstream network | `ufw status` — check with `ufw allow 2053/tcp` |
| Docker not running | System crash or OOM | `systemctl restart docker` |
| Nginx `502 Bad Gateway` | Panel container down | `xray-infra restart marzban` |
| `nginx -t` fails | Config syntax error | Check `/var/log/nginx/xray-infra-error.log` |
| Locked out of SSH | Password auth was disabled | Use your SSH key — or access via VPS console |

### Reading logs

```bash
# Live Xray errors
xray-infra logs xray

# Live Nginx errors
xray-infra logs nginx

# Marzban container journal
xray-infra logs marzban

# Full install log
cat /opt/xray-infra/logs/install-*.log
```

---

## Security Recommendations

- **Change the admin password** immediately after first login
- **Use SSH key authentication only** — password login is already disabled by this installer
- **Keep everything updated** — run `xray-infra update` at least weekly
- **Do not expose the panel port in public DNS** — only share the URL with trusted users
- **Monitor Fail2ban** — `fail2ban-client status sshd`
- **Enable 2FA** in the panel if supported (Marzban supports TOTP)
- **Review UFW rules** periodically — `ufw status numbered`
- **Rotate the admin password** every 90 days

---

## Support

- **GitHub:** [https://github.com/PicoBaz](https://github.com/PicoBaz)
- **Telegram:** [https://t.me/PicoBaz](https://t.me/PicoBaz)

Issues, pull requests, and feature suggestions are welcome on GitHub.

---

## License

MIT © 2026 [PicoBaz](https://github.com/PicoBaz) — see [LICENSE](LICENSE)