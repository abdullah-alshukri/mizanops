@echo off
echo.
echo ============================================================
echo  MizanOps - Quick Start
echo ============================================================
echo.

cd /d C:\Users\asus2\Downloads\Projects\mizanops

echo [1/5] Installing root dependencies...
call npm install
echo.

echo [2/5] Regenerating Prisma client (SQLite)...
cd apps\api
call npx prisma generate
cd ..\..
echo.

echo [3/5] Creating SQLite database and running migrations...
cd apps\api
call npx prisma migrate dev --name init
cd ..\..
echo.

echo [4/5] Seeding initial data...
cd apps\api
call npx prisma db seed
cd ..\..
echo.

echo [5/5] Starting development servers...
echo.
echo  Frontend : http://localhost:3000
echo  API      : http://localhost:4000
echo  Swagger  : http://localhost:4000/api/docs
echo  Login    : demo@mizanops.com / Demo@12345
echo.
call npm run dev
