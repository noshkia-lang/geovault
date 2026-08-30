# GeoKnowledge Vault (GeoVault)

پایلوت یک «مغز دوم ژئوتکنیکی» برای استفاده کاملاً محلی و آفلاین است. فایل‌های کتابخانه موجود در پوشه والد دست‌نخورده می‌مانند؛ برنامه در همین پوشه `GeoVault` توسعه داده می‌شود.

## قابلیت‌های فاز اول

- ثبت آموخته با چهار بخش مهندسی: مشاهده، تحلیل علت، اقدام و درس‌آموخته
- دسته‌بندی آموخته و اتصال چند پروژه/تگ در مدل داده
- جست‌وجوی سریع فارسی/انگلیسی با SQLite FTS5
- ثبت مراجع و استخراج متن صفحه‌به‌صفحه PDF با PyMuPDF
- پیوست تصویر/PDF با انتخاب فایل، Drag & Drop و `Ctrl+V`
- ذخیره فایل‌ها در پوشه محلی مدیریت‌شده و OCR محلی اختیاری
- رابط دسکتاپ Electron با React + TypeScript

## معماری پوشه‌ها

```text
GeoVault/
├─ backend/
│  ├─ app/
│  │  ├─ db.py                 # اتصال SQLite و راه‌اندازی schema
│  │  ├─ main.py               # APIهای FastAPI و استخراج PDF
│  │  └─ schemas.py            # مدل‌های ورودی API
│  └─ requirements.txt
├─ data/
│  └─ schema.sql               # اسکیمای رابطه‌ای + FTS5 + triggerها
├─ electron/
│  ├─ main.cjs                 # پنجره Electron و اجرای backend
│  └─ preload.cjs
├─ scripts/
│  └─ dev.cjs                  # اجرای Vite و Electron در حالت توسعه
├─ src/
│  ├─ api.ts
│  ├─ App.tsx                  # داشبورد و فرم‌های پایلوت
│  ├─ types.ts
│  └─ styles.css
└─ package.json
```

## طراحی دیتابیس

هسته داده از این رابطه‌ها تشکیل شده است:

- `knowledge_entries`: یادداشت فنی ساختاریافته
- `projects` و `entry_projects`: پروژه‌ها و رابطه چندبه‌چند با آموخته‌ها
- `tags`، `tag_aliases` و `entry_tags`: برچسب و مترادف؛ نرمال‌سازی فارسی در API انجام می‌شود
- `reference_documents` و `reference_pages`: مرجع و متن استخراج‌شده هر صفحه
- `entry_references`: ارجاع دقیق آموخته به صفحه یا بازه صفحات
- `attachments`: تصویر/PDF/فایل، کپشن، مسیر نسبی و متن OCR
- `knowledge_fts` و `reference_pages_fts`: ایندکس FTS5 با محتوای خارجی و triggerهای همگام‌سازی

برای جزئیات کامل ستون‌ها و قیود به [schema.sql](data/schema.sql) مراجعه کنید.

## اجرای پایلوت در PowerShell

پیش‌نیازها:

1. Node.js LTS به‌همراه npm
2. Python 3.11 یا جدیدتر

در PowerShell:

```powershell
cd "F:\My library\Library\Books\GeoVault"

python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r backend\requirements.txt

npm install
npm run dev
```

در اولین اجرا، backend دیتابیس را به‌صورت خودکار در مسیر داده Electron می‌سازد. در حالت توسعه معمولاً این مسیر زیر `%APPDATA%` خواهد بود. برای اجرای backend مستقل و تست API:

```powershell
.\.venv\Scripts\Activate.ps1
$env:GEOVAULT_DATA_DIR = "$PWD\data"
python -m uvicorn backend.app.main:app --host 127.0.0.1 --port 8765 --reload
```

سپس در ترمینال دوم:

```powershell
npm run web
```

## ساخت نسخه Portable ویندوز

پس از تأیید پایلوت:

```powershell
npm run dist:win
```

خروجی Portable در پوشه `dist` قرار می‌گیرد. برای انتشار واقعی بهتر است مسیر داده از کد جدا بماند و قبل از Restore، نسخه برنامه از دیتابیس بکاپ تهیه کند.

## APIهای فعلی

```text
GET  /api/health
GET  /api/projects
POST /api/projects
GET  /api/entries?q=نیلینگ
POST /api/entries
POST /api/entries/with-attachments
GET  /api/entries/{entry_id}/attachments
GET  /api/attachments/{attachment_id}/file
GET  /api/references
POST /api/references
GET  /api/references/{reference_id}/pages/{page_number}
POST /api/references/{reference_id}/extract
```

## گام‌های بعدی پیشنهادی

1. پیاده‌سازی Attachments با مسیرهای نسبی، Clipboard paste و Drag & Drop
2. فعال‌سازی کامل OCR فارسی/انگلیسی با Tesseract محلی
3. PDF Viewer داخلی با deep-link به صفحه و هایلایت عبارت
4. بکاپ/Restore اتمیک ZIP
5. جست‌وجوی معنایی اختیاری و کاملاً local با embedding model

### وضعیت OCR

در این فاز، اگر `pytesseract` و موتور Tesseract روی سیستم موجود باشند، OCR هنگام ذخیره تصویر اجرا می‌شود. در غیر این صورت تصویر بدون خطا ذخیره می‌شود و وضعیت OCR به‌صورت `failed` ثبت می‌شود. برای فعال‌سازی کامل، Tesseract ویندوز را همراه با language data فارسی (`fas`) نصب کنید و مطمئن شوید `tesseract.exe` در PATH قرار دارد.

## اجرای سریع بدون PowerShell

برای اجرای روزمره، روی فایل زیر دوبار کلیک کنید:

```text
GeoVault-Launcher.vbs
```

این فایل برنامه را بدون نمایش پنجره PowerShell یا Command Prompt اجرا می‌کند. فایل `GeoVault-Launcher.cmd` نیز گزینه جایگزین است.
