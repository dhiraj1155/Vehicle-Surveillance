@echo off
echo ========================================
echo STARTING SEAMLESS VEHICLE SURVEILLANCE PIPELINE
echo ========================================

echo.
echo [1/6] Checking system requirements...
echo - Checking Python installation...
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not found! Please install Python 3.8+
    pause
    exit /b 1
)

echo - Checking Node.js installation...
node --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Node.js not found! Please install Node.js 16+
    pause
    exit /b 1
)

echo - Checking MongoDB connection...
echo [INFO] MongoDB connection will be verified when server starts

echo.
echo [2/6] Cleaning up any existing processes...
taskkill /f /im python.exe 2>nul
taskkill /f /im node.exe 2>nul
timeout /t 2 /nobreak >nul

echo.
echo [3/6] Setting up backend environment...
cd /d "D:\ADVANCED VEHICLE SURVILLENCE SYSTEM\backend"

echo - Activating virtual environment...
call venv\Scripts\activate.bat
if errorlevel 1 (
    echo ERROR: Failed to activate virtual environment!
    echo Please ensure virtual environment exists in backend\venv\
    pause
    exit /b 1
)

echo - Checking environment file...
if not exist ".env" (
    echo WARNING: .env file not found! Creating default...
    echo MONGODB_URI=mongodb://localhost:27017/vehicle_surveillance > .env
    echo TESSERACT_PATH=C:\Program Files\Tesseract-OCR\tesseract.exe >> .env
    echo.
    echo Please edit .env file with your MongoDB connection string
    echo Press any key to continue...
    pause
)

echo.
echo [4/6] Testing Tesseract configuration...
cd src
python test_complete_tesseract.py >nul 2>&1
if errorlevel 1 (
    echo WARNING: Tesseract test failed, but continuing...
) else (
    echo - Tesseract configuration verified
)

echo.
echo [5/6] Starting backend server...
echo [INFO] Backend server starting on http://localhost:5000
echo [INFO] Press Ctrl+C to stop the server
echo.

REM Create temporary batch file for backend
echo @echo off > temp_backend.bat
echo cd /d "D:\ADVANCED VEHICLE SURVILLENCE SYSTEM\backend" >> temp_backend.bat
echo call venv\Scripts\activate.bat >> temp_backend.bat
echo cd src >> temp_backend.bat
echo python server.py >> temp_backend.bat
echo pause >> temp_backend.bat

start "Backend Server" cmd /k temp_backend.bat

echo.
echo [6/6] Starting frontend servers...
cd /d "D:\ADVANCED VEHICLE SURVILLENCE SYSTEM\frontend"

echo - Installing dependencies (if needed)...
if not exist "node_modules" (
    echo Installing frontend dependencies...
    npm install
    if errorlevel 1 (
        echo ERROR: Failed to install frontend dependencies!
        pause
        exit /b 1
    )
)

echo - Starting frontend server (Node.js)...
echo [INFO] Frontend server starting on http://localhost:3000
echo [INFO] Press Ctrl+C to stop the server
echo.

REM Create temporary batch file for frontend server
echo @echo off > temp_frontend.bat
echo cd /d "D:\ADVANCED VEHICLE SURVILLENCE SYSTEM\frontend" >> temp_frontend.bat
echo node server.js >> temp_frontend.bat
echo pause >> temp_frontend.bat

start "Frontend Server" cmd /k temp_frontend.bat

echo - Starting frontend development server (Vite)...
echo [INFO] Frontend dev server starting on http://localhost:5173
echo [INFO] Press Ctrl+C to stop the server
echo.

REM Create temporary batch file for frontend dev server
echo @echo off > temp_frontend_dev.bat
echo cd /d "D:\ADVANCED VEHICLE SURVILLENCE SYSTEM\frontend" >> temp_frontend_dev.bat
echo npm run dev >> temp_frontend_dev.bat
echo pause >> temp_frontend_dev.bat

start "Frontend Dev Server" cmd /k temp_frontend_dev.bat

echo.
echo ========================================
echo PIPELINE STARTED SUCCESSFULLY!
echo ========================================
echo.
echo Backend Server:     http://localhost:5000
echo Frontend Server:    http://localhost:3000
echo Frontend Dev Server: http://localhost:5173
echo.
echo The pipeline is now running seamlessly:
echo 1. Upload videos through the web interface
echo 2. Automatic license plate detection
echo 3. Real-time progress tracking
echo 4. Results stored in database
echo.
echo Both servers are running in separate windows.
echo Close those windows to stop the pipeline.
echo.
echo Cleaning up temporary files...
timeout /t 5 /nobreak >nul
del temp_backend.bat 2>nul
del temp_frontend.bat 2>nul
del temp_frontend_dev.bat 2>nul
echo.
pause