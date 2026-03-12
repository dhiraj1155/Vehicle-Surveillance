@echo off
echo ========================================
echo Restarting Server with Optimized Settings
echo ========================================

echo.
echo [1/3] Stopping any running server processes...
taskkill /f /im python.exe 2>nul
timeout /t 2 /nobreak >nul

echo [2/3] Activating virtual environment...
cd /d "D:\ADVANCED VEHICLE SURVILLENCE SYSTEM\backend"
call venv\Scripts\activate.bat

echo [3/3] Starting optimized server...
cd src
echo.
echo Server starting with:
echo - 15-minute timeout for extraction
echo - Optimized image processing
echo - Limited to 200 images per session
echo.
python server.py

pause

