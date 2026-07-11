@echo off
echo.
echo ============================================================
echo  MizanOps - PostgreSQL Baseline Setup
echo  الخطوة 1 من 2: تحديث DATABASE_URL
echo ============================================================
echo.
echo اذهب إلى https://neon.tech وسجّل دخول بـ GitHub (مجاني)
echo أنشئ مشروعاً اسمه "mizanops"
echo انسخ Connection String ثم عدّل الملف:
echo.
echo   mizanops\apps\api\.env
echo.
echo غيّر هذا السطر:
echo   DATABASE_URL="file:./dev.db"
echo.
echo إلى رابط PostgreSQL من Neon مثل:
echo   DATABASE_URL="postgresql://user:pass@ep-xxx.neon.tech/neondb?sslmode=require"
echo.
echo بعد التعديل اضغط أي مفتاح للمتابعة...
pause > nul

echo.
echo ============================================================
echo  الخطوة 2 من 2: تهيئة قاعدة البيانات
echo ============================================================
echo.

cd /d C:\Users\asus2\Downloads\Projects\mizanops\apps\api

echo [1/3] توليد Prisma Client (PostgreSQL)...
call npx prisma generate
echo.

echo [2/3] تطبيق الـ migrations...
call npx prisma migrate deploy
echo.

echo [3/3] بذر البيانات الأساسية...
call npx prisma db seed
echo.

echo ============================================================
echo  اكتمل! الآن شغّل:
echo    cd ..\..
echo    npm run dev
echo ============================================================
pause
