@echo off
echo.
echo ============================================================
echo  MizanOps - Sprint 1 Fix Installation
echo ============================================================
echo.
echo [1/3] Installing missing packages in apps/api...
cd apps\api
call npm install supertest @types/supertest --save-dev
echo.
echo [2/3] Installing tailwindcss-animate in apps/web...
cd ..\web
call npm install tailwindcss-animate --save-dev
echo.
echo [3/3] Back to root...
cd ..\..
echo.
echo Done! Now run:
echo   npm run db:generate
echo   npm run db:migrate
echo   npm run db:seed
echo   npm run dev
echo.
pause
