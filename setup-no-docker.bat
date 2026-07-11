@echo off
echo.
echo ============================================================
echo  MizanOps - Setup Guide (No Docker)
echo ============================================================
echo.
echo Docker غير مثبت على جهازك. لديك خيارات:
echo.
echo الخيار 1 (الأسرع): تثبيت Docker Desktop
echo   https://www.docker.com/products/docker-desktop/
echo   بعد التثبيت: npm run docker:up
echo.
echo الخيار 2: تشغيل PostgreSQL و Redis يدوياً
echo.
echo   PostgreSQL:
echo     1. حمّل من: https://www.postgresql.org/download/windows/
echo     2. ثبّت وأنشئ قاعدة بيانات اسمها: mizanops
echo     3. المستخدم: mizanops   كلمة المرور: changeme_strong_password
echo.
echo   Redis (Windows):
echo     1. حمّل Memurai (بديل Redis لـ Windows):
echo        https://www.memurai.com/get-memurai
echo     2. أو استخدم WSL2 وشغّل: redis-server
echo.
echo   بعد تشغيلهما يدوياً:
echo     npm run db:generate
echo     npm run db:migrate
echo     npm run db:seed
echo     npm run dev
echo.
echo الخيار 3 (مؤقت للاختبار): PostgreSQL السحابي المجاني
echo   https://neon.tech  أو  https://supabase.com
echo   أنشئ مشروعاً مجانياً واستخدم رابط الاتصال في .env
echo.
pause
