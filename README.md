# MizanOps — منصة التشغيل المالي الذكي

> **MVP v1.0** — نظام إدارة مالية متكامل متعدد المنشآت

---

## المتطلبات

| المتطلب | الإصدار |
|---------|---------|
| Node.js | ≥ 18.x |
| npm | ≥ 9.x |
| PostgreSQL | ≥ 15 (أو Neon Serverless) |

---

## البنية

```
mizanops/
├── apps/
│   ├── api/          ← NestJS Backend (Port 4000)
│   └── web/          ← Next.js 14 Frontend (Port 3000)
└── packages/
    └── types/        ← Shared TypeScript types
```

---

## إعداد البيئة

### 1. متغيرات البيئة — Backend

إنشاء ملف `apps/api/.env`:

```env
DATABASE_URL="postgresql://user:pass@host/db?sslmode=require"
DIRECT_URL="postgresql://user:pass@host/db?sslmode=require"
JWT_SECRET="your-secret-key-min-32-chars"
JWT_EXPIRY="15m"
JWT_REFRESH_EXPIRY="7d"
API_PORT=4000
APP_URL="http://localhost:3000"
NODE_ENV="development"
STORAGE_DRIVER="local"
UPLOAD_DIR="./uploads"
```

### 2. متغيرات البيئة — Frontend

إنشاء ملف `apps/web/.env.local`:

```env
NEXT_PUBLIC_API_URL="http://localhost:4000/api/v1"
```

---

## تشغيل المشروع

### تثبيت التبعيات

```bash
cd mizanops
npm install
```

### قاعدة البيانات

```bash
cd apps/api

# رفع الـ Schema إلى قاعدة البيانات
npx prisma db push

# توليد Prisma Client
npx prisma generate

# تشغيل البيانات الأولية
npx prisma db seed
```

### تشغيل الـ API

```bash
cd apps/api

# Development
npm run dev

# Production
npm run build && npm run start
```

### تشغيل الـ Frontend

```bash
cd apps/web

# Development
npm run dev

# Production
npm run build && npm run start
```

---

## حساب Demo

بعد تشغيل الـ Seed:

```
Email:    demo@mizanops.com
Password: Demo@12345
```

---

## تشغيل الاختبارات

```bash
cd apps/api

# Sprint 2
npm run test:e2e:sprint2

# Sprint 3
npm run test:e2e:sprint3

# Sprint 4
npm run test:e2e:sprint4

# Sprint 5
npm run test:e2e:sprint5

# Sprint 6
npm run test:e2e:sprint6

# Sprint 7 — Security & Integrity
npm run test:e2e:sprint7

# Regression كاملة
npm run test:e2e:regression

# جميع الاختبارات معاً
npm run test:e2e:all
```

---

## توثيق الـ API

بعد تشغيل الـ API في Development:

```
http://localhost:4000/api/docs
```

---

## قاعدة البيانات

**الجداول الرئيسية (35+ جدول):**

```
tenants, users, roles, permissions, user_roles
customers, suppliers, invoices, invoice_items, expenses, payments
collection_cases, collection_activities, promise_to_pays
cash_flow_settings, planned_cash_movements, cash_flow_alerts
bank_accounts, bank_statement_imports, bank_statement_lines, reconciliation_matches
documents, document_links
financial_insights, assistant_queries, assistant_feedback, report_exports
audit_logs, notifications, refresh_tokens
```

---

## التخزين

**Development:** Local file system (`./uploads/`)

**Production:** تغيير `STORAGE_DRIVER=s3` وإضافة:
```env
AWS_BUCKET=mizanops-documents
AWS_REGION=me-south-1
AWS_ACCESS_KEY_ID=...
AWS_SECRET_ACCESS_KEY=...
```

ثم uncomment `S3StorageAdapter` في `storage.service.ts`.

---

## CORS

يدعم المشروع طلبات من `APP_URL` المحددة في `.env`.

لإضافة origins إضافية، عدّل `main.ts`:

```typescript
app.enableCors({ origin: ['http://localhost:3000', 'https://your-domain.com'], credentials: true });
```

---

## Build & Deploy

```bash
# Build API
cd apps/api && npm run build

# Build Frontend
cd apps/web && npm run build

# Start API (production)
node dist/main

# Start Frontend (production)
npm run start
```

---

## الاتصال

**MizanOps MVP v1.0**
منصة التشغيل المالي الذكي للمنشآت الصغيرة والمتوسطة
