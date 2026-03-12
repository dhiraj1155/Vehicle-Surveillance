@echo off
echo ========================================
echo Starting Advanced Vehicle Surveillance System
echo ========================================

echo.
echo [1/4] Checking virtual environment...
cd /d "D:\ADVANCED VEHICLE SURVILLENCE SYSTEM\backend"
if not exist "venv\Scripts\activate.bat" (
    echo ERROR: Virtual environment not found!
    echo Please run: python -m venv venv
    pause
    exit /b 1
)

echo [2/4] Activating virtual environment...
call venv\Scripts\activate.bat

echo [3/4] Checking environment file...
if not exist ".env" (
    echo WARNING: .env file not found!
    echo Creating template .env file...
    echo MONGODB_URI=mongodb://localhost:27017/vehicle_surveillance > .env
    echo TESSERACT_PATH=C:\Program Files\Tesseract-OCR\tesseract.exe >> .env
    echo.
    echo Please edit .env file with your MongoDB connection string
    echo Press any key to continue...
    pause
)

echo [4/4] Starting backend server...
cd src
echo.
echo Backend server starting on http://localhost:5000
echo Press Ctrl+C to stop the server
echo.
python server.py

pause

