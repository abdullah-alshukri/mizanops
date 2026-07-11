# 🏦 تقرير Sprint 5 — التسويات البنكية وخزانة المستندات
## MizanOps — منصة التشغيل المالي الذكي

**التاريخ:** 14 مايو 2026  
**المدة:** يوم واحد  
**الحالة:** ✅ مكتمل — 32/32 اختباراً ناجحاً

---

## 1. ملخص تنفيذي

تم تحويل MizanOps في هذا السبرنت من منصة تسجّل العمليات المالية إلى منصة تُطابق الواقع البنكي بالسجلات الداخلية. تشمل المنجزات:

- **مركز تسويات بنكية** يستورد كشوف الحساب ويقترح التطابقات تلقائياً
- **محرك مطابقة** (Matching Engine v0.1) بنظام درجات موزون
- **خزانة مستندات مالية** مرتبطة بالمعاملات
- **4 صفحات Frontend** جديدة كاملة

---

## 2. نتائج الاختبارات

```
Test Suites: 1 passed, 1 total
Tests:       32 passed, 32 total
Time:        102.789 s
```

### تفصيل الاختبارات

| القسم | عدد الاختبارات | النتيجة |
|-------|---------------|---------|
| 401 Unauthenticated | 4 | ✅ |
| Bank Accounts — CRUD + Tenant Isolation | 6 | ✅ |
| Bank Statement Import + Deduplication | 4 | ✅ |
| Reconciliation Engine | 9 | ✅ |
| Documents — Upload / Links / Soft Delete | 9 | ✅ |
| **المجموع** | **32** | **✅ 100%** |

---

## 3. الوحدات المبنية

### 3.1 BankAccountsModule
**الملفات:**
- `src/modules/bank/dto/bank-account.dto.ts`
- `src/modules/bank/bank-accounts.service.ts`
- `src/modules/bank/bank-accounts.controller.ts`

**الـ Endpoints:**
| Method | Path | الوصف |
|--------|------|-------|
| POST | /bank-accounts | إنشاء حساب بنكي |
| GET | /bank-accounts | قائمة الحسابات |
| GET | /bank-accounts/:id | تفاصيل حساب |
| PATCH | /bank-accounts/:id | تعديل حساب |
| PATCH | /bank-accounts/:id/status | تغيير الحالة |
| DELETE | /bank-accounts/:id | حذف (يحوّل إلى INACTIVE إذا كانت له imports) |

**قواعد العمل:**
- الحساب تابع لـ Tenant واحد فقط
- لا يُحذف حساب له عمليات استيراد — يُعطّل فقط
- كل إجراء يُسجّل في Audit Log

---

### 3.2 BankStatementsModule
**الملفات:**
- `src/modules/bank/bank-statements.service.ts`
- `src/modules/bank/bank-statements.controller.ts`

**الـ Endpoints:**
| Method | Path | الوصف |
|--------|------|-------|
| POST | /bank-statements/import | استيراد CSV |
| GET | /bank-statements | قائمة الاستيرادات |
| GET | /bank-statements/:id | تفاصيل استيراد |
| GET | /bank-statements/:id/lines | أسطر كشف الحساب |
| DELETE | /bank-statements/:id | حذف استيراد |

**محرك الاستيراد:**
- يدعم CSV (إلزامي)
- يقرأ الأعمدة: date, description, reference, amount, direction, balance
- يُنتج تقرير استيراد: rowsRead / rowsInserted / duplicatesSkipped / rowsRejected

**نظام منع التكرار (Fingerprint):**
```typescript
fingerprint = bankAccountId + transactionDate + amount + direction + normalizedDescription + referenceNumber
```
- إذا تكرر السطر → `duplicatesSkipped++`، لا يُنشأ من جديد
- فهرس `@@unique([bankAccountId, fingerprint])` في قاعدة البيانات

---

### 3.3 ReconciliationModule — مركز التسوية
**الملفات:**
- `src/modules/bank/reconciliation.service.ts`
- `src/modules/bank/reconciliation.controller.ts`

**الـ Endpoints:**
| Method | Path | الوصف |
|--------|------|-------|
| GET | /reconciliation/overview | إحصائيات التسوية |
| GET | /reconciliation/unmatched-lines | الحركات غير المتطابقة |
| GET | /reconciliation/matched-lines | الحركات المتطابقة |
| GET | /reconciliation/lines/:id | تفاصيل سطر |
| GET | /reconciliation/lines/:id/suggestions | اقتراحات المطابقة |
| POST | /reconciliation/matches | إنشاء مطابقة |
| DELETE | /reconciliation/matches/:id | إلغاء مطابقة |
| PATCH | /reconciliation/lines/:id/ignore | تجاهل سطر |

**Overview يُرجع:**
```json
{
  "totalLines": 4,
  "matchedLines": 1,
  "unmatchedLines": 3,
  "ignoredLines": 0,
  "reconciliationRate": 25,
  "reconciledImports": 2
}
```

---

### 3.4 Matching Engine v0.1

**القرار التنفيذي:** لا Auto-Match — المحرك يقدّم اقتراحات فقط، المحاسب هو من يعتمد.

**منطق الاقتراح:**
- سطر CREDIT → يبحث في `Payments`
- سطر DEBIT → يبحث في `Expenses`

**نظام التقييم (100 نقطة):**

| العامل | النقاط |
|--------|-------|
| تطابق المبلغ بالكامل | +50 |
| تطابق المرجع (referenceNumber) | +25 |
| قرب التاريخ (≤3 أيام) | +15 |
| اسم العميل/المورد في الوصف | +10 |

**تصنيف النتيجة:**
- 90–100 → Strong Match
- 70–89 → Possible Match
- أقل من 70 → لا يُقترح

**دورة حياة المطابقة:**
```
UNMATCHED → SUGGESTED → MATCHED (باعتماد المحاسب)
MATCHED → UNMATCHED (بإلغاء المطابقة)
UNMATCHED → IGNORED (بتجاهل السطر)
```

---

### 3.5 DocumentsModule — خزانة المستندات
**الملفات:**
- `src/modules/documents/documents.service.ts`
- `src/modules/documents/documents.controller.ts`
- `src/modules/documents/documents.module.ts`

**الـ Endpoints:**
| Method | Path | الوصف |
|--------|------|-------|
| POST | /documents/upload | رفع مستند |
| GET | /documents | قائمة المستندات |
| GET | /documents/:id | تفاصيل مستند |
| GET | /documents/:id/download-url | رابط تحميل (Signed URL) |
| PATCH | /documents/:id | تعديل بيانات مستند |
| DELETE | /documents/:id | حذف منطقي (Soft Delete) |
| POST | /documents/:id/links | ربط بمعاملة |
| GET | /documents/:id/links | عرض الروابط |
| DELETE | /documents/:id/links/:linkId | فك ربط |

**أنواع المستندات:**
- `INVOICE_ATTACHMENT` — مرفق فاتورة
- `EXPENSE_RECEIPT` — إيصال مصروف
- `BANK_STATEMENT` — كشف حساب
- `PAYMENT_PROOF` — إثبات دفع
- `CONTRACT` — عقد
- `OTHER` — أخرى

**الكيانات القابلة للربط:**
- Invoice
- Expense
- Payment
- BankStatementImport
- BankStatementLine

---

## 4. قاعدة البيانات — الجداول الجديدة

### bank_accounts
```
id, tenantId, name, bankName, maskedAccount, currency,
openingBalance, notes, status (ACTIVE|INACTIVE),
createdAt, updatedAt
```

### bank_statement_imports
```
id, tenantId, bankAccountId,
fileName, importedByUserId,
rowsRead, rowsInserted, duplicatesSkipped, rowsRejected,
status (PROCESSING|COMPLETED|FAILED),
createdAt
```

### bank_statement_lines
```
id, tenantId, bankStatementImportId, bankAccountId,
transactionDate, description, referenceNumber,
amount, direction (CREDIT|DEBIT),
runningBalance, fingerprint,
reconciliationStatus (UNMATCHED|SUGGESTED|MATCHED|IGNORED),
rawPayload (JSON), createdAt
```
**فهرس:** `@@unique([bankAccountId, fingerprint])`

### reconciliation_matches
```
id, tenantId, bankStatementLineId,
matchedEntityType (PAYMENT|EXPENSE), matchedEntityId,
matchedAmount, matchType (SUGGESTED_ACCEPTED|MANUAL),
confidenceScore, matchedByUserId,
matchedAt, unmatchedAt,
status (ACTIVE|REVERSED)
```

### documents
```
id, tenantId, fileName, mimeType, fileSize,
checksum (SHA-256), storageKey,
category (DocumentCategory), notes,
uploadedById, deletedAt,
createdAt, updatedAt
```

### document_links
```
id, tenantId, documentId,
entityType, entityId,
linkedByUserId, createdAt
```

**Enums جديدة:**
```prisma
enum BankAccountStatus { ACTIVE / INACTIVE }
enum ImportStatus { PROCESSING / COMPLETED / FAILED }
enum LineDirection { CREDIT / DEBIT }
enum ReconciliationStatus { UNMATCHED / SUGGESTED / MATCHED / IGNORED }
enum MatchEntityType { PAYMENT / EXPENSE }
enum MatchType { SUGGESTED_ACCEPTED / MANUAL }
enum MatchStatus { ACTIVE / REVERSED }
enum DocumentCategory { INVOICE_ATTACHMENT / EXPENSE_RECEIPT / BANK_STATEMENT / PAYMENT_PROOF / CONTRACT / OTHER }
```

---

## 5. الصلاحيات الجديدة (65 Permission إجمالاً)

```
bank_accounts:read, create, update, delete
bank_statements:read, import, delete
reconciliation:read, match, unmatch, ignore
documents:read, upload, update, delete, link, unlink, download
```

---

## 6. الواجهات الأمامية

| الصفحة | المسار | الوصف |
|--------|--------|-------|
| مركز التسويات | `/reconciliation` | KPIs + جدول الحركات + قائمة الحسابات |
| رفع كشف حساب | `/reconciliation/import` | اختيار حساب + رفع CSV + preview |
| مساحة المطابقة | `/reconciliation/lines/[id]` | تفاصيل سطر + اقتراحات + قبول/رفض |
| خزانة المستندات | `/documents` | جدول + بحث + فلترة + رفع |

### تحديثات Dashboard
- بطاقات التسويات البنكية (إجمالي / متطابق / غير متطابق / نسبة التسوية)
- تنبيه "يوجد X حركة بنكية تحتاج مراجعة"
- روابط سريعة: رفع كشف حساب، خزانة المستندات

---

## 7. الأمان والجودة

### Tenant Isolation ✅
- جميع الاستعلامات تُصفّي بـ `tenantId`
- Tenant B لا يرى بيانات Tenant A في أي مورد
- الوصول المباشر بـ ID يُعيد 404 للـ Tenant الخاطئ

### RBAC ✅
- كل endpoint يتحقق من الصلاحية المناسبة
- 401 للغير مُسجّل، 403 للغير مُخوّل

### Audit Logs ✅
- إنشاء/تعديل/حذف حسابات بنكية
- استيراد كشوف الحساب
- مطابقة / إلغاء مطابقة
- رفع / حذف / ربط مستندات

### Data Integrity ✅
- Fingerprint Unique Constraint على سطور الكشف
- Soft Delete على المستندات (deletedAt)
- ReconciliationMatch يحتفظ بسجل الإلغاء (unmatchedAt / REVERSED)

---

## 8. الإصلاحات التقنية المطلوبة

| الإصلاح | السبب |
|---------|-------|
| Single-line Prisma enums → multi-line | Prisma لا يدعم `enum X { A B }` |
| حذف نماذج stub قديمة (BankAccount/Document) | تعارض مع النماذج الجديدة |
| إضافة `tenant @relation` للنماذج الجديدة | Prisma يطلب العلاقة العكسية |
| PrismaService → lazy connect مع try/catch | Neon pooler يرفض `$connect()` المباشر |

---

## 9. لقطات الشاشة المؤكدة

| الصفحة | الحالة |
|--------|--------|
| `/cash-flow` (Sprint 4) | ✅ |
| التدفقات المخططة — Modal | ✅ |
| `/reconciliation` — مركز التسويات | ✅ |
| `/reconciliation/import` — رفع كشف | ✅ |
| `/documents` — خزانة المستندات | ✅ |
| `/documents` — Modal رفع مستند | ✅ |

---

## 10. الديون التقنية والقرارات المؤجلة

| الميزة | القرار |
|--------|--------|
| S3 حقيقي للملفات | مؤجل — حالياً: storageKey في DB بدون رفع فعلي |
| OCR للمستندات | مؤجل لـ Sprint 7+ |
| Open Banking / Bank Feed | مؤجل — البنية جاهزة |
| إنشاء Payment مباشرة من سطر بنكي | مؤجل — يتطلب إعادة بناء دورة القيد |
| إنشاء Expense مباشرة من سطر بنكي | مؤجل |
| Auto-Match (مطابقة تلقائية) | مؤجل عمداً — Matching Engine v0.2 |

---

## 11. ملخص Sprint 5 مقارنة بالهدف

| المعيار | الهدف | النتيجة |
|---------|-------|---------|
| BankAccountsModule | ✅ | ✅ |
| BankStatementsImportModule | ✅ | ✅ |
| ReconciliationModule | ✅ | ✅ |
| Matching Suggestions v0.1 | ✅ | ✅ |
| DocumentsModule | ✅ | ✅ |
| Document Linking | ✅ | ✅ |
| `/reconciliation` | ✅ | ✅ |
| `/reconciliation/import` | ✅ | ✅ |
| `/reconciliation/lines/[id]` | ✅ | ✅ |
| `/documents` | ✅ | ✅ |
| لا تكرار في السطور البنكية | ✅ | ✅ |
| Matching + Unmatch | ✅ | ✅ |
| Tenant Isolation | ✅ | ✅ |
| RBAC مكتمل | ✅ | ✅ |
| Audit Logs | ✅ | ✅ |
| 32/32 PASS | ✅ | ✅ |

---

## 12. جاهزية النظام الكاملة

| Sprint | النطاق | الاختبارات | الحالة |
|--------|--------|-----------|--------|
| Sprint 0-1 | Auth + RBAC + Tenants | ✅ | مكتمل |
| Sprint 2 | Customers + Suppliers + Invoices + Expenses | 25/25 | مكتمل |
| Sprint 3 | Payments + Collections + Aging | 22/22 | مكتمل |
| Sprint 4 | Cash Flow Forecasting | 27/27 | مكتمل |
| Sprint 5 | Bank Reconciliation + Document Vault | 32/32 | مكتمل ✅ |
| **المجموع** | | **106/106** | **100%** |

---

*التقرير صادر عن فريق MizanOps — 14 مايو 2026*
