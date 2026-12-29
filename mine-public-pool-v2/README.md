# Public Pool V2 — Umbrel Community App

سولو ماینینگ بیتکوین با داشبورد مدرن Public Pool V2، متصل مستقیم به نود
بیتکوینی که روی آمبریل نصب کرده‌اید. این پوشه یک **Community App Store** کامل
برای آمبریل است (فرمت جدید آمبریل: ریپو شامل `umbrel-app-store.yml` + پوشهٔ اپ).

مرجع دقیق رابط و روش اتصال: [Public Pool V2 — Overview](https://web.public-pool.io/#overview)

ساختار (همین‌طور که باید روی گیت‌هاب باشد):

```
umbrel-store/                         ← ریشهٔ ریپو (نام دلخواه)
├── umbrel-app-store.yml              ← تعریف فروشگاه (id: mine)
├── .github/workflows/build.yml      ← می‌سازد و پوش می‌کند ایمیج چندمعماری
└── mine-public-pool-v2/             ← پوشهٔ اپ (نام باید با پیشوند store شروع شود)
    ├── umbrel-app.yml
    ├── docker-compose.yml
    ├── Dockerfile
    ├── hooks/pre-start
    ├── icon.png
    ├── 1.png  2.png  3.png
    └── README.md
```

> اگر می‌خواهید پیشوند `mine` را عوض کنید، باید هم‌زمان ۴ جا را تغییر دهید:
> نام پوشهٔ اپ، `id` در `umbrel-app-store.yml`، `id` در `umbrel-app.yml`،
> و `APP_HOST` در `docker-compose.yml` (`<app-id>_server_1`).

---

## راهنمای گام‌به‌گام

### ۱) ساخت ریپوی گیت‌هاب
- در GitHub یک ریپوی **Public** جدید بسازید (مثلاً `umbrel-store`).
- تمام محتوای پوشهٔ `umbrel-store/` این پروژه را به ریشهٔ ریپو آپلود کنید
  (شامل پوشهٔ مخفی `.github` — مطمئن شوید `.github` هم آپلود شده).

### ۲) ساخت و پوش ایمیج (قبل از نصب روی آمبریل)
آمبریل موقع نصب ایمیج را از ریجیستری می‌کشد (خودش نمی‌سازد)، پس باید ایمیج
را بسازید:
- در ریپو بروید به تب **Actions** → **Build public-pool-v2 image** →
  **Run workflow**.
- صبر کنید تا سبز شود. این کار ایمیج چندمعماری (arm64/x86) را روی
  `ghcr.io/<یوزر-شما>/public-pool-v2` پوش می‌کند و دایجست را در
  `mine-public-pool-v2/docker-compose.yml` ثبت (پین) می‌کند.
- **مهم:** در GitHub → **Packages** → پکیج `public-pool-v2` →
  **Package settings** دید آن را **Public** کنید، وگرنه آمبریل نمی‌تواند
  ایمیج را بکشد.

### ۳) افزودن فروشگاه در آمبریل
- در آمبریل: **App Store → ⋯ (بالا سمت راست) → Community App Stores**.
- آدرس ریپو را بچسبانید (مثلاً `https://github.com/<یوزر-شما>/umbrel-store`)
  و **Add** کنید.
- فروشگاه «My Umbrel Apps» ظاهر می‌شود.

### ۴) نصب اپ
- اپ **Public Pool V2** را پیدا کنید و نصب کنید.
- پیش‌نیاز: اپ **Bitcoin Node** نصب و کاملاً همگام‌سازی شده باشد.

### ۵) اتصال ماینر — همان صفحهٔ رسمی `Connect miner`
1. اپ را باز کنید و در بالای صفحهٔ **Overview** روی **Connect miner** بزنید.
2. در بخش **Pool URL**، آدرس را کپی کنید. برای ماینر روی شبکهٔ داخلی:
   - `stratum+tcp://umbrel.local:3333`
   - یا `stratum+tcp://IP_آمبریل:3333` (مثلاً `stratum+tcp://192.168.1.20:3333`)
3. در بخش **Username**، فرمت رسمی را استفاده کنید:
   `<BTC address>.<worker name>`
   مثال: `bc1q...mybitaxe` (پسوند بعد از نقطه اختیاری است).
4. برای Stratum V1، **Password** را `x` بگذارید.

منوی رسمی شامل **Overview**، **Blocks**، **Find your miners**، **My Miners**،
**High scores** و **Donate** است و تغییری در آن داده نشده است. وقتی ماینری
بلاک بزند، کل پاداش به آدرس خودش می‌رسد.

---

## تغییر شبکه / تنظیمات
پیش‌فرض `mainnet` است. برای testnet4/regtest/signet، در
`mine-public-pool-v2/docker-compose.yml` سرویس `server` را ویرایش کنید:
```yaml
environment:
  POOL_NETWORK: "testnet4"
```
سایر متغیرهای `POOL_*` در README پروژهٔ مبدأ مستند شده‌اند.

## عیب‌یابی
- **بالا نیامدن / خطای دسترسی `/data`:** اطمینان از اجرای hook پیش‌شروع
  (مالکیت را به ۱۰۰۰۱ می‌دهد)؛ در غیر این صورت دستی:
  `sudo chown -R 10001:10001 ~/umbrel/app-data/mine-public-pool-v2/data`
- **ماینر وصل نمی‌شود:** پورت `3333` روی شبکهٔ LAN باز باشد و فایروال مانع
  نشود.
- **بلاک دیر دیده می‌شود:** `POOL_BITCOIN_ZMQ_HASHBLOCK` تنظیم باشد؛ در غیر
  این صورت به RPC long-polling برمی‌گردد.
