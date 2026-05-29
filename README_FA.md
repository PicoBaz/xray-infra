# XRAY-INFRA — زیرساخت حرفه‌ای V2Ray/Xray

یک سیستم استقرار زیرساخت کاملاً خودکار، ماژولار و Production-Ready برای VPN مبتنی بر V2Ray/Xray روی VPS لینوکسی.

---

## قابلیت‌ها

- تشخیص خودکار سیستم‌عامل (Ubuntu 22.04+، Debian 11+)
- نصب Docker و Docker Compose
- فعال‌سازی BBR و بهینه‌سازی TCP/UDP
- پیکربندی خودکار فایروال UFW
- Fail2ban و سخت‌افزاری‌سازی SSH
- SSL خودکار از Let's Encrypt (تمدید اتوماتیک)
- Reverse Proxy با Nginx (HTTP/2 و هدرهای امنیتی)
- انتخاب پنل: Marzban، 3X-UI یا Hiddify
- تولید QR Code و لینک Subscription
- لاگ‌گیری ساختارمند و چرخش لاگ
- سرویس‌های Systemd با راه‌اندازی مجدد خودکار
- پشتیبان‌گیری و بازیابی اتوماتیک
- سرویس Watchdog برای دسترسی بالا

---

## پیش‌نیازها

- یک VPS تمیز با Ubuntu 22.04+ یا Debian 11+
- دسترسی root یا sudo
- یک دامنه که به IP سرور شما اشاره می‌کند (رکورد A)
- پورت‌های باز: 22، 80، 443 و پورت پنل (پیش‌فرض 2053)

---

## نصب

### ۱. دریافت پروژه

```bash
git clone https://github.com/PicoBaz/xray-infra.git
cd xray-infra
```

### ۲. اجرای نصب‌کننده

```bash
sudo bash install.sh
```

نصب‌کننده به‌صورت خودکار:
1. سیستم‌عامل را تشخیص می‌دهد
2. از شما می‌خواهد پنل را انتخاب کنید (Marzban / 3X-UI / Hiddify)
3. دامنه و ایمیل شما را دریافت می‌کند
4. تمام مراحل نصب را اجرا می‌کند

---

## دسترسی به پنل

پس از نصب:

| مورد        | مقدار                               |
|-------------|--------------------------------------|
| آدرس پنل    | `https://your-domain.com:2053`       |
| نام کاربری  | در پایان نصب نمایش داده می‌شود       |
| رمز عبور    | در پایان نصب نمایش داده می‌شود       |
| فایل اطلاعات | ذخیره در `.credentials` (chmod 600) |

---

## نگهداری

### پشتیبان‌گیری

```bash
sudo bash scripts/maintenance/backup.sh create
sudo bash scripts/maintenance/backup.sh list
sudo bash scripts/maintenance/backup.sh restore /var/backups/xray-infra/backup-YYYYMMDD.tar.gz
```

### به‌روزرسانی

```bash
sudo bash scripts/maintenance/update.sh
```

### حذف پروژه

```bash
sudo bash scripts/maintenance/uninstall.sh
```

---

## عیب‌یابی

| مشکل                   | راه‌حل                                                         |
|------------------------|------------------------------------------------------------------|
| پنل در دسترس نیست      | بررسی `systemctl status marzban` یا `docker ps`               |
| خطای SSL               | اجرای دستی `certbot renew`                                     |
| پورت مسدود است         | بررسی `ufw status` — افزودن قانون با `ufw allow PORT/tcp`     |
| Docker اجرا نمی‌شود   | بررسی `systemctl status docker`                                |
| خطاهای Nginx           | بررسی `nginx -t` و `/var/log/nginx/error.log`                  |

### مشاهده لاگ‌ها

```bash
tail -f /var/log/xray/error.log
tail -f /var/log/nginx/xray-infra-error.log
journalctl -u marzban -f
```

---

## توصیه‌های امنیتی

- بلافاصله بعد از نصب رمز ادمین را تغییر دهید
- فقط از احراز هویت SSH Key استفاده کنید (ورود با رمز به‌صورت پیش‌فرض غیرفعال است)
- سیستم را به‌روز نگه دارید: `sudo bash scripts/maintenance/update.sh`
- پورت پنل را در رکوردهای DNS عمومی قرار ندهید
- لاگ‌های Fail2ban را بررسی کنید: `fail2ban-client status sshd`
- در صورت پشتیبانی، 2FA را در پنل فعال کنید

---

## ساختار پروژه

```
xray-infra/
├── install.sh                    # نقطه ورود نصب‌کننده اصلی
├── core/
│   ├── system/
│   │   ├── prerequisites.sh      # نصب بسته‌ها و Docker
│   │   └── performance.sh        # BBR، sysctl، محدودیت‌ها
│   ├── network/
│   │   └── firewall.sh           # پیکربندی UFW
│   └── security/
│       └── hardening.sh          # SSH، fail2ban، سخت‌افزاری‌سازی
├── services/
│   ├── certbot/ssl.sh            # SSL از Let's Encrypt
│   └── nginx/reverse_proxy.sh    # Reverse Proxy با Nginx
├── panel/
│   ├── marzban/install.sh
│   ├── 3xui/install.sh
│   └── hiddify/install.sh
├── docker/
│   └── docker-compose.full.yml
├── configs/
│   └── xray/config.json          # کانفیگ پایه Xray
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

