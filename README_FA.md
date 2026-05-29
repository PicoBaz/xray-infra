<div align="center">

```
 ██╗  ██╗██████╗  █████╗ ██╗   ██╗    ██╗███╗   ██╗███████╗██████╗  █████╗
 ╚██╗██╔╝██╔══██╗██╔══██╗╚██╗ ██╔╝    ██║████╗  ██║██╔════╝██╔══██╗██╔══██╗
  ╚███╔╝ ██████╔╝███████║ ╚████╔╝     ██║██╔██╗ ██║█████╗  ██████╔╝███████║
  ██╔██╗ ██╔══██╗██╔══██║  ╚██╔╝      ██║██║╚██╗██║██╔══╝  ██╔══██╗██╔══██║
 ██╔╝ ██╗██║  ██║██║  ██║   ██║       ██║██║ ╚████║██║     ██║  ██║██║  ██║
 ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝       ╚═╝╚═╝  ╚═══╝╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝
```

**زیرساخت V2Ray/Xray سطح Production — استقرار با یک دستور**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)]()
[![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%2B-E95420?logo=ubuntu&logoColor=white)](https://ubuntu.com)
[![Debian](https://img.shields.io/badge/Debian-11%2B-A81D33?logo=debian&logoColor=white)](https://debian.org)
[![Docker](https://img.shields.io/badge/Docker-required-2496ED?logo=docker&logoColor=white)](https://docker.com)
[![GitHub](https://img.shields.io/badge/GitHub-PicoBaz-181717?logo=github)](https://github.com/PicoBaz)
[![Telegram](https://img.shields.io/badge/Telegram-PicoBaz-2CA5E0?logo=telegram)](https://t.me/PicoBaz)

یک سیستم استقرار زیرساخت VPN کاملاً خودکار، ماژولار و Self-Hosted مبتنی بر V2Ray/Xray.  
**یک دستور** روی VPS خام اجرا کن — پنل آماده با SSL، ریورس پروکسی، فایروال، BBR و تنظیم پرفورمنس، همه به‌صورت اتوماتیک.

</div>

---

## فهرست مطالب

- [شروع سریع](#شروع-سریع)
- [پیش‌نیازها](#پیش‌نیازها)
- [نصب — مرحله به مرحله](#نصب--مرحله-به-مرحله)
    - [فاز ۱ — پیش‌نیازها](#فاز-۱--پیش‌نیازها)
    - [فاز ۲ — تنظیم پرفورمنس](#فاز-۲--تنظیم-پرفورمنس)
    - [فاز ۳ — فایروال](#فاز-۳--فایروال)
    - [فاز ۴ — سخت‌افزاری‌سازی امنیت](#فاز-۴--سختافزاریسازی-امنیت)
    - [فاز ۵ — Docker](#فاز-۵--docker)
    - [فاز ۶ — SSL](#فاز-۶--ssl)
    - [فاز ۷ — ریورس پروکسی](#فاز-۷--ریورس-پروکسی)
    - [فاز ۸ — پنل](#فاز-۸--پنل)
    - [فاز ۹ — سرویس‌های Systemd](#فاز-۹--سرویسهای-systemd)
- [گزینه‌های پنل](#گزینههای-پنل)
- [بعد از نصب](#بعد-از-نصب)
- [ابزار مدیریت CLI](#ابزار-مدیریت-cli)
- [ساختار پروژه](#ساختار-پروژه)
- [نگهداری](#نگهداری)
- [عیب‌یابی](#عیبیابی)
- [توصیه‌های امنیتی](#توصیههای-امنیتی)
- [پشتیبانی](#پشتیبانی)
- [مجوز](#مجوز)

---

## شروع سریع

```bash
sudo bash <(curl -sL https://raw.githubusercontent.com/PicoBaz/xray-infra/main/install.sh)
```

یا از طریق git clone:

```bash
git clone https://github.com/PicoBaz/xray-infra.git
cd xray-infra
sudo bash install.sh
```

> **توجه:** اجرا باید با دسترسی root باشد. اسکریپت در صورت اجرا بدون root، خودکار متوقف می‌شود.

---

## پیش‌نیازها

| مورد | نیاز |
|------|------|
| سیستم‌عامل | Ubuntu 22.04 / 24.04 یا Debian 11 / 12 |
| دسترسی | Root یا `sudo` |
| RAM | حداقل ۵۱۲ مگابایت (۱ گیگ+ توصیه می‌شود) |
| دیسک | حداقل ۵ گیگابایت آزاد |
| دامنه | یک رکورد A که به IP سرور اشاره کند |
| پورت‌ها | 22، 80، 443 باید از بیرون قابل دسترس باشند |

> **DNS باید قبل از اجرای نصب‌کننده تنظیم شده باشد.** اگر دامنه به IP سرور resolve نشود، مرحله SSL شکست می‌خورد.

---

## نصب — مرحله به مرحله

نصب‌کننده را اجرا کن و پرامت‌ها را دنبال کن. در ادامه هر مرحله با ورودی‌های مورد نیاز و خروجی‌های مورد انتظار توضیح داده شده است.

---

### فاز ۱ — پیش‌نیازها

**چه اتفاقی می‌افتد:** سیستم آپدیت می‌شود، تمام وابستگی‌های لازم نصب می‌شوند. Docker و Docker Compose در صورت نبود نصب می‌شوند. همگام‌سازی زمان NTP فعال می‌شود.

**ورودی لازم ندارد.** خروجی نمونه:

```
[۱۴:۳۰:۲۲] [INFO]  Updating package lists...
[۱۴:۳۰:۳۵] [OK]    System updated
[۱۴:۳۰:۳۵] [INFO]  Installing required packages...
[۱۴:۳۱:۱۰] [OK]    Prerequisites installed
[۱۴:۳۱:۱۰] [INFO]  Installing Docker...
[۱۴:۳۱:۴۵] [OK]    Docker installed: 26.x.x
[۱۴:۳۱:۵۰] [OK]    Docker Compose installed: v2.x.x
[۱۴:۳۱:۵۱] [OK]    NTP time sync enabled
```

---

### فاز ۲ — تنظیم پرفورمنس

**چه اتفاقی می‌افتد:** کرنل برای workload پروکسی throughput-بالا تنظیم می‌شود. کنترل ازدحام BBR در صورت پشتیبانی کرنل فعال می‌شود. اندازه بافر TCP/UDP، محدودیت‌های اتصال و file descriptor ها به مقادیر Production ارتقا می‌یابند.

**ورودی لازم ندارد.** خروجی نمونه:

```
[۱۴:۳۱:۵۵] [OK]    BBR congestion control enabled
[۱۴:۳۱:۵۵] [OK]    Sysctl tuning applied
[۱۴:۳۱:۵۶] [OK]    File descriptor limits configured (1,000,000)
[۱۴:۳۱:۵۶] [OK]    Performance tuning complete
```

> اگر کرنل از BBR پشتیبانی نکند: `[WARN] BBR unavailable on this kernel — skipping` — این خطا نیست.

---

### فاز ۳ — فایروال

**چه اتفاقی می‌افتد:** UFW ریست می‌شود، سپس پورت‌های زیر باز می‌شوند:

| پروتکل | پورت‌های باز شده |
|--------|-----------------|
| TCP | 22, 80, 443, 2053, 2083, 2087, 2096, 8080, 8443 |
| UDP | 443, 8443 |
| TCP | پورت پنل انتخابی شما (مثلاً 2053) |

**ورودی لازم ندارد.** خروجی نمونه:

```
[۱۴:۳۲:۰۰] [OK]    Firewall enabled — ports: 22 80 443 ... (TCP), 443 8443 (UDP)
```

---

### فاز ۴ — سخت‌افزاری‌سازی امنیت

**چه اتفاقی می‌افتد:** SSH سخت‌افزاری می‌شود (ورود root فقط با کلید، احراز هویت با رمز غیرفعال، حداکثر ۳ تلاش). Fail2ban با بن ۲۴ ساعته بعد از ۳ تلاش ناموفق SSH تنظیم می‌شود. سرویس‌های سیستمی غیرضروری (Bluetooth، CUPS، Avahi) غیرفعال می‌شوند.

**ورودی لازم ندارد.** خروجی نمونه:

```
[۱۴:۳۲:۱۰] [OK]    SSH hardened
[۱۴:۳۲:۱۱] [OK]    Fail2ban configured (SSH: 3 retries, 24h ban)
[۱۴:۳۲:۱۱] [INFO]  Disabled unused service: avahi-daemon
[۱۴:۳۲:۱۱] [OK]    System hardening complete
```

> **هشدار مهم:** بعد از این فاز، ورود SSH با رمز غیرفعال می‌شود. مطمئن شو که SSH key روی سرور تنظیم کرده‌ای وگرنه ممکن است قفل شوی.

---

### فاز ۵ — Docker Stack

**چه اتفاقی می‌افتد:** اگر Docker نصب نباشد، از طریق اسکریپت رسمی Docker نصب می‌شود. Docker Compose plugin هم تأیید یا نصب می‌شود.

**ورودی لازم ندارد.**

---

### فاز ۶ — SSL

**چه اتفاقی می‌افتد:** گواهی TLS از Let's Encrypt برای دامنه‌ات دریافت می‌شود. یک cron job روزانه ساعت ۰۳:۰۰ برای تمدید خودکار ایجاد می‌شود.

**ورودی لازم ندارد** (دامنه و ایمیل در ابتدا گرفته شده‌اند).

خروجی نمونه — موفق:

```
[۱۴:۳۳:۰۰] [INFO]  Requesting SSL certificate for vpn.example.com...
[۱۴:۳۳:۳۰] [OK]    SSL certificate issued for vpn.example.com
[۱۴:۳۳:۳۰] [OK]    Auto-renewal scheduled (daily 03:00)
```

خروجی نمونه — شکست:

```
[ERROR] Failed to obtain SSL certificate for vpn.example.com.
        Ensure DNS A record points here and port 80 is open.
```

---

### فاز ۷ — ریورس پروکسی

**چه اتفاقی می‌افتد:** Nginx به‌عنوان ریورس پروکسی جلوی پنل نصب و تنظیم می‌شود. تمام ترافیک HTTP به HTTPS ریدایرکت می‌شود. TLS 1.2 و 1.3 اجباری می‌شود. هدرهای امنیتی (HSTS، X-Frame-Options، CSP) اعمال می‌شود.

**ورودی لازم ندارد.** خروجی نمونه:

```
[۱۴:۳۴:۰۰] [OK]    Reverse proxy active: https://vpn.example.com → :2053
```

---

### فاز ۸ — پنل

این **مرحله تعاملی اصلی** است — پرامت‌ها **در ابتدای نصب** نمایش داده می‌شوند، قبل از شروع فازهای خودکار.

#### انتخاب پنل

```
  Select panel to install:
  1) Marzban   — Python/FastAPI, modern API, recommended
  2) 3X-UI     — Feature-rich fork, web-based config editor
  3) Hiddify   — Multi-protocol, multi-CDN, auto-config

  Choice [1-3, default=1]:
```

**عدد ۱، ۲ یا ۳ را تایپ کن و Enter بزن.** اگر بدون ورودی Enter بزنی، Marzban انتخاب می‌شود.

#### پرامت دامنه

```
  Domain (e.g. vpn.example.com):
```

دامنه کامل خود را وارد کن. مثال: `vpn.example.com`

اعتبارسنجی انجام می‌شود — در صورت فرمت اشتباه دوباره پرسیده می‌شود:

```
  [WARN]  Invalid domain format. Try again.
  Domain (e.g. vpn.example.com):
```

#### پرامت ایمیل

```
  Admin email (for SSL cert):
```

یک آدرس ایمیل معتبر وارد کن. فقط برای اعلان‌های انقضای Let's Encrypt استفاده می‌شود.

#### پرامت پورت پنل

```
  Panel port [default: 2053]:
```

برای قبول پیش‌فرض `2053` فقط Enter بزن، یا یک شماره پورت دلخواه وارد کن. پورت به‌صورت خودکار به فایروال اضافه می‌شود.

**پرامت رمز عبور وجود ندارد — رمز ادمین به‌صورت خودکار تولید می‌شود** (۲۰ کاراکتر تصادفی) و در پایان نمایش داده می‌شود.

---

### فاز ۹ — سرویس‌های Systemd

**چه اتفاقی می‌افتد:** Log rotation برای تمام فایل‌های لاگ Xray و پنل تنظیم می‌شود (نگهداری ۱۴ روزه). یک سرویس watchdog systemd ثبت می‌شود که تمام سرویس‌ها را مانیتور می‌کند و هر کدام که متوقف شود را به‌صورت خودکار راه‌اندازی مجدد می‌کند.

**ورودی لازم ندارد.** خروجی نمونه:

```
[۱۴:۳۵:۰۰] [INFO]  Log rotation configured (14 days)
[۱۴:۳۵:۰۱] [INFO]  Watchdog service registered
[۱۴:۳۵:۰۱] [OK]    Systemd services configured
```

---

## نصب کامل — خروجی نهایی

وقتی همه فازها موفق می‌شوند، نصب‌کننده خلاصه‌ای چاپ می‌کند:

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

> اطلاعات ورود همچنین در `/opt/xray-infra/.credentials` با دسترسی `chmod 600` ذخیره می‌شود. فقط root می‌تواند این فایل را بخواند.

---

## گزینه‌های پنل

### Marzban *(توصیه‌شده)*

- رابط وب تمیز + REST API کامل
- محدودیت ترافیک و تاریخ انقضا برای هر کاربر
- تولید لینک Subscription و QR Code داخلی
- پشتیبانی از VMess، VLESS، Trojan، Shadowsocks، WireGuard
- مبتنی بر Docker، راه‌اندازی مجدد خودکار

### 3X-UI

- ویرایشگر کانفیگ Inbound مبتنی بر وب
- آمار ترافیک real-time به ازای هر کلاینت
- مدیریت داخلی کانفیگ Xray
- پشتیبانی از تمام پروتکل‌های اصلی

### Hiddify

- طراحی شده برای استقرار در مقیاس بزرگ
- ویژگی‌های چند-CDN و ضدسانسور
- تولید خودکار کانفیگ برای اپ‌های مختلف کلاینت
- پورتال‌های جداگانه برای ادمین و کاربران

---

## بعد از نصب

مرورگر را باز کن و به آدرس زیر برو:

```
https://your-domain.com:2053
```

با اطلاعات ورودی که در پایان نصب چاپ شده وارد شو.

**اولین قدم‌ها داخل پنل:**

1. بلافاصله رمز ادمین را تغییر بده
2. اولین Inbound را بساز (پروتکل، پورت، transport)
3. یک کاربر / کلاینت اضافه کن
4. لینک Subscription یا QR Code برای کلاینت تولید کن
5. لینک را در اپ کلاینت import کن یا QR Code را اسکن کن (v2rayNG، Hiddify، Shadowrocket و ...)

---

## ابزار مدیریت CLI

بعد از نصب، `xray-infra` به‌عنوان دستور سراسری سیستم در دسترس است:

```bash
xray-infra status          # نمای کلی سلامت سرویس‌ها
xray-infra info            # نمایش URL پنل و اطلاعات ورود
xray-infra logs xray       # لاگ زنده خطاهای Xray
xray-infra logs nginx      # لاگ زنده خطاهای Nginx
xray-infra logs marzban    # journal کانتینر Marzban
xray-infra restart         # راه‌اندازی مجدد همه سرویس‌ها
xray-infra restart nginx   # راه‌اندازی مجدد یک سرویس خاص
xray-infra backup          # ایجاد بکاپ با timestamp
xray-infra update          # آپدیت پکیج‌ها + pull ایمیج‌های Docker
xray-infra uninstall       # حذف کامل راهنماشده
xray-infra help            # نمایش همه دستورها
```

### نمونه خروجی `xray-infra status`

```
  XRAY-INFRA STATUS

  ● docker
  ● nginx
  ● marzban
  ● xray-infra-watchdog

  Panel: https://vpn.example.com:2053
```

---

## ساختار پروژه

```
xray-infra/
├── install.sh                      ← نقطه ورود برای کاربران
├── installer/
│   └── xray-infra-cli.sh           ← ابزار CLI مدیریت
├── core/
│   ├── system/
│   │   ├── prerequisites.sh        ← پکیج‌ها، Docker، NTP
│   │   └── performance.sh          ← BBR، sysctl، ulimit
│   ├── network/
│   │   └── firewall.sh             ← تنظیم UFW
│   └── security/
│       └── hardening.sh            ← SSH، fail2ban، پاکسازی سرویس
├── services/
│   ├── certbot/
│   │   └── ssl.sh                  ← Let's Encrypt + تمدید خودکار
│   └── nginx/
│       └── reverse_proxy.sh        ← Nginx با TLS 1.3 + هدرهای امنیتی
├── panel/
│   ├── marzban/install.sh
│   ├── 3xui/install.sh
│   └── hiddify/install.sh
├── configs/
│   └── xray/config.json            ← کانفیگ پایه VMess · VLESS · Trojan · gRPC
├── docker/
│   └── docker-compose.full.yml     ← stack کامل اختیاری با Watchtower
├── scripts/
│   ├── maintenance/
│   │   ├── backup.sh               ← ایجاد / بازیابی / لیست / پاکسازی
│   │   ├── update.sh               ← آپدیت سیستم + ایمیج‌های Docker
│   │   └── uninstall.sh            ← حذف کامل راهنماشده
│   └── utils/
│       ├── systemd.sh              ← logrotate + ثبت watchdog
│       └── watchdog.sh             ← راه‌اندازی مجدد خودکار سرویس کرش‌کرده
├── utils/
│   ├── helpers.sh                  ← UUID، رمز، IP، اعتبارسنجی
│   └── qrcode.sh                   ← رندر QR Code در ترمینال
├── logs/                           ← لاگ‌های نصب (ایجاد خودکار)
└── docs/
    ├── README.md
    ├── README_FA.md
    └── README_AR.md
```

---

## نگهداری

### بکاپ

```bash
xray-infra backup             # ایجاد بکاپ جدید
xray-infra backup list        # لیست بکاپ‌های موجود
xray-infra backup restore /var/backups/xray-infra/backup-20260101-120000.tar.gz
```

بکاپ‌ها در `/var/backups/xray-infra/` ذخیره و به مدت ۷ روز نگهداری می‌شوند.

محتوای بکاپ:
- `/etc/xray` — کانفیگ Xray
- `/opt/marzban` یا `/opt/3xui` — داده و محیط پنل
- `/etc/nginx/sites-available` — کانفیگ Nginx
- `/etc/letsencrypt/renewal` — تنظیمات تمدید گواهی
- `/opt/xray-infra/.credentials` — اطلاعات ورود ادمین

### آپدیت

```bash
xray-infra update
```

پکیج‌های سیستم را آپدیت می‌کند، آخرین ایمیج‌های Docker را pull می‌کند و سرویس‌ها را بدون downtime راه‌اندازی مجدد می‌کند.

### حذف

```bash
xray-infra uninstall
```

از تو خواسته می‌شود `yes` تایپ کنی. حذف‌کننده تمام کانتینرها، کانفیگ‌ها، unit های systemd و تنظیمات را حذف می‌کند. گواهی‌های SSL در `/etc/letsencrypt` **حفظ می‌شوند** و باید در صورت نیاز به‌صورت دستی حذف شوند.

---

## عیب‌یابی

| علامت | احتمال علت | راه‌حل |
|-------|-----------|--------|
| پنل بعد از نصب در دسترس نیست | کانتینر هنوز در حال شروع است | ۳۰ تا ۶۰ ثانیه صبر کن، سپس `xray-infra status` |
| خطای SSL در مرورگر | گواهی صادر نشده یا منقضی شده | `certbot renew --force-renewal` |
| پورت ۲۰۵۳ قابل دسترس نیست | فایروال یا شبکه upstream | `ufw status` — `ufw allow 2053/tcp` |
| Docker اجرا نمی‌شود | کرش سیستم یا OOM | `systemctl restart docker` |
| Nginx خطای ۵۰۲ می‌دهد | کانتینر پنل متوقف است | `xray-infra restart marzban` |
| `nginx -t` شکست می‌خورد | خطای نحو در کانفیگ | بررسی `/var/log/nginx/xray-infra-error.log` |
| قفل شدن از SSH | احراز هویت با رمز غیرفعال شد | از SSH key استفاده کن — یا از کنسول VPS وارد شو |

### خواندن لاگ‌ها

```bash
# خطاهای زنده Xray
xray-infra logs xray

# خطاهای زنده Nginx
xray-infra logs nginx

# journal کانتینر Marzban
xray-infra logs marzban

# لاگ کامل نصب
cat /opt/xray-infra/logs/install-*.log
```

---

## توصیه‌های امنیتی

- **بلافاصله رمز ادمین را تغییر بده** بعد از اولین ورود
- **فقط از SSH key استفاده کن** — ورود با رمز قبلاً توسط این نصب‌کننده غیرفعال شده
- **همه‌چیز را به‌روز نگه دار** — حداقل هفتگی `xray-infra update` اجرا کن
- **پورت پنل را در DNS عمومی expose نکن** — فقط URL را با کاربران مورد اعتماد به اشتراک بگذار
- **Fail2ban را مانیتور کن** — `fail2ban-client status sshd`
- **2FA را فعال کن** در پنل در صورت پشتیبانی (Marzban از TOTP پشتیبانی می‌کند)
- **قوانین UFW را مرور کن** — `ufw status numbered`
- **رمز ادمین را هر ۹۰ روز بچرخان**

---

## پشتیبانی

- **گیت‌هاب:** [https://github.com/PicoBaz](https://github.com/PicoBaz)
- **تلگرام:** [https://t.me/PicoBaz](https://t.me/PicoBaz)

Issues، pull request ها و پیشنهادات feature روی GitHub خوش‌آمد هستند.

---

## مجوز

MIT © 2026 [PicoBaz](https://github.com/PicoBaz) — مراجعه به [LICENSE](LICENSE)