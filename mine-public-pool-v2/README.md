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
    ├── patches/device-names.patch  ← اصلاح برچسب دستگاه در High scores
    ├── entrypoint.sh
    ├── hooks/pre-start
    ├── data/.gitkeep              ← پوشهٔ persistent data برای نصب تازه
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
### حالت خودکار: تنظیم Difficulty بعد از پیشنهاد ماینر
این بسته `POOL_STRATUM_SUGGESTED_DIFFICULTY` را روی `initial` تنظیم می‌کند؛ یعنی اگر
ماینر با `mining.suggest_difficulty` مقدار Difficulty پیشنهاد دهد، آن مقدار فقط
مقدار شروع است و VarDiff می‌تواند بعد از آن Difficulty را تغییر دهد.

پس از نصب یا update، کانتینر را recreate کنید و ماینر را reconnect کنید. هدف
پیش‌فرض upstream تقریباً یک سهم در هر ۳۰ ثانیه است. اگر می‌خواهید حالت `fixed`
را فعال کنید، مقدار متغیر را به `fixed` تغییر دهید، کانتینر را recreate و ماینر را
reconnect کنید.

قبل از ماینینگ واقعی روی mainnet، رفتار این حالت را روی regtest آزمایش کنید.
سایر متغیرهای `POOL_*` در README پروژهٔ مبدأ مستند شده‌اند.

## پورت‌ها
`port: 8090` در `umbrel-app.yml` پورت میزبان رابط کاربری از طریق `app_proxy` است؛
`APP_PORT: 8080` در `docker-compose.yml` پورت داخلی سرویس Public Pool است. طبق
قرارداد Umbrel این دو مقدار نقش‌های متفاوتی دارند و نباید یکی شوند. پورت `3333`
هم endpoint مستقل Stratum برای ماینرهاست. باز شدن نهایی URL از طریق proxy باید
روی دستگاه Umbrel تست شود.

## عیب‌یابی
- **بالا نیامدن / خطای دسترسی `/data`:** entrypoint کانتینر قبل از اجرای
  استخر، پوشهٔ mountشده را برای UID/GID ۱۰۰۰۱ قابل‌نوشتن می‌کند و سپس
  امتیاز root را رها می‌کند. نیازی به `chown` دستی یا حذف دیتابیس نیست.
  hook پیش‌شروع هم مسیر واقعی داده را آماده می‌کند.
- **ماینر وصل نمی‌شود:** پورت `3333` روی شبکهٔ LAN باز باشد و فایروال مانع
  نشود.
- **Device در High scores برابر Unknown است:** نام device از کاربر username
  (مثل `address.worker`) خوانده نمی‌شود، بلکه از فیلد user agent پیام
  `mining.subscribe` ساخته می‌شود. برخی نسخه‌های NerdOS برای مدل‌های Gamma
  نام `NerdOCTAXE-γ` یا `NerdHaxe-γ` با حرف یونانی می‌فرستند؛ طبقه‌بند
  بالادست این نام‌ها را رد می‌کرد. patch همراه این بسته فقط این دو نام شناخته‌شده
  را به برچسب‌های ASCII امن (`NerdOCTAXE-Gamma` و `NerdHaxe-Gamma`) تبدیل می‌کند
  و ظاهر داشبورد یا پروتکل ماینینگ را تغییر نمی‌دهد. برای دیده شدن اصلاح روی
  رکورد قدیمی، ماینر باید shareای بفرستد که رکورد همان آدرس را به‌روز کند؛ لازم
  نیست دیتابیس حذف شود. رکورد قدیمی بدون user agent تا آن زمان Unknown می‌ماند.
- **خالی شدن کادر Find your miners / My Miners:** این رفتار stock داشبورد است و
  نشانهٔ از دست رفتن SQLite نیست. پس از جستجو، آدرس در fragment URL به شکل
  `#miner/<address>` نگه داشته می‌شود؛ همان URL را bookmark کنید تا دوباره
  باز شود.
- **بلاک دیر دیده می‌شود:** `POOL_BITCOIN_ZMQ_HASHBLOCK` تنظیم باشد؛ در غیر
  این صورت به RPC long-polling برمی‌گردد.
