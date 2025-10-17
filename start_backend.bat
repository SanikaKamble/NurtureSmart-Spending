@echo off
echo Starting Nurture Backend API...
echo.

cd backend

echo Installing dependencies...
call npm install

echo.
echo Starting server...
echo Server will be available at: http://localhost:3000
echo API Health Check: http://localhost:3000/api/health
echo.

call npm run dev

pause
