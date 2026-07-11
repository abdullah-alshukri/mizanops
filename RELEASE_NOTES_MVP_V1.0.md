# MizanOps MVP v1.0 — Release Notes

**تاريخ الإصدار:** 15 مايو 2026
**الإصدار:** 1.0.0-MVP

---

## ما يتضمنه هذا الإصدار

### المنصة

MizanOps هو نظام إدارة مالية تشغيلية متعدد المنشآت (Multi-Tenant SaaS) يتيح للشركات الصغيرة والمتوسطة:

- إدارة العمليات المالية اليومية
- تتبع التحصيل والذمم
- التنبؤ بالتدفق النقدي
- التسويات البنكية الآلية
- خزانة المستندات الرقمية
- التقارير التنفيذية الذكية
- المساعد المالي المبني على البيانات

---

## الميزات المُطلقة

### 🔐 المصادقة والصلاحيات (Sprint 1)
- JWT + Refresh Token Rotation
- RBAC كامل: OWNER / ADMIN / FINANCE_MANAGER / ACCOUNTANT / COLLECTIONS / VIEWER
- 72 صلاحية دقيقة
- عزل كامل بين المنشآت

### 💼 العمليات المالية (Sprint 2)
- إدارة العملاء والموردين
- فواتير مع بنود وضرائب وخصومات
- تتبع المصروفات بالتصنيف
- دورة حياة كاملة: DRAFT → ISSUED → PARTIAL → PAID / CANCELLED

### 💳 المدفوعات والتحصيل (Sprint 3)
- تسجيل المدفوعات ومتابعة الرصيد
- مركز التحصيل مع Aging Analysis
- Collection Cases مع سجل الأنشطة
- وعود السداد والتتبع

### 📈 التدفق النقدي (Sprint 4)
- Forecast ذكي 30/60/90 يوم
- التدفقات المخططة (INCOME/EXPENSE)
- محاكاة السيناريوهات
- تنبيهات السيولة الآلية

### 🏦 التسويات البنكية (Sprint 5)
- استيراد CSV مع منع التكرار (Fingerprint)
- Matching Engine v0.1 بنظام Scoring (100 نقطة)
- Match / Unmatch / Ignore
- خزانة المستندات مع Document Linking
- Storage Adapter Pattern (Local → S3)

### 🧠 الذكاء التنفيذي (Sprint 6)
- Financial Health Score (0-100) بأربعة أبعاد
- Insights Engine (7 قواعد تشغيل، Auto-generate/close)
- 5 تقارير تنفيذية مع Export PDF/CSV
- Financial Assistant (13 Intent، Data-grounded)
- Feedback loop على إجابات المساعد

---

## الأرقام

| المعيار | القيمة |
|---------|--------|
| إجمالي الاختبارات | 138+ |
| Endpoints الـ API | 100+ |
| جداول قاعدة البيانات | 35+ |
| صفحات Frontend | 20+ |
| صلاحيات RBAC | 72 |

---

## القيود المعروفة في هذه النسخة

| القيد | التوضيح |
|-------|---------|
| S3 Storage | يتطلب تفعيل يدوي (البنية جاهزة) |
| OCR المستندات | غير متاح — مؤجل لـ Phase 2 |
| Open Banking Feed | غير متاح — مؤجل لـ Phase 2 |
| Auto-Match في التسويات | مؤجل — يتطلب Matching Engine v0.2 |
| إنشاء Payment من سطر بنكي | مؤجل |
| قوائم مالية رسمية (P&L, B/S) | التقارير الحالية تشغيلية للإدارة |
| تكامل مع أنظمة محاسبية | مؤجل لـ Phase 2 |
| Multi-currency متقدم | SAR الافتراضي، دعم محدود للعملات الأخرى |
| Mobile App | مؤجل |

---

## المزايا المؤجلة إلى Phase 2

- Matching Engine v0.2 (Auto-Match)
- Open Banking Feed
- OCR للمستندات
- تكامل Zatca/Fatoorah
- قوائم مالية رسمية
- Multi-branch support
- Mobile Application
- Advanced Analytics Dashboard
- API Webhooks

---

## متطلبات التشغيل

- Node.js ≥ 18
- PostgreSQL ≥ 15 (أو Neon Serverless)
- Storage: Local disk أو S3-compatible

---

*MizanOps MVP v1.0 — منصة التشغيل المالي الذكي*
