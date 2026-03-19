#!/bin/bash

# ========================================
# STARTING SEAMLESS VEHICLE SURVEILLANCE PIPELINE (macOS)
# ========================================

echo ""
echo "[1/6] Checking system requirements..."
echo "- Checking Python installation..."
if ! command -v python3 &> /dev/null; then
    echo "ERROR: Python 3 not found! Please install Python 3.8+"
    exit 1
fi

echo "- Checking Node.js installation..."
if ! command -v node &> /dev/null; then
    echo "ERROR: Node.js not found! Please install Node.js 16+"
    exit 1
fi

echo "- Checking MongoDB connection..."
echo "[INFO] MongoDB connection will be verified when server starts"

echo ""
echo "[2/6] Cleaning up any existing processes..."
# Killing processes on ports 5000 (backend), 5001 (proxy), and 5173 (dev)
lsof -ti:5000,5001,5173 | xargs kill -9 2>/dev/null
sleep 2

echo ""
echo "[3/6] Setting up backend environment..."
PROJECT_ROOT="$(pwd)"
cd "$PROJECT_ROOT/backend"

if [ ! -d "venv" ]; then
    echo "[INFO] Virtual environment not found. Creating one..."
    python3 -m venv venv
fi

# We will use the global python3 as it already has the required dependencies
echo "- Using global Python environment..."
# Check for Flask as a proxy for all dependencies
if ! python3 -c "import flask" &> /dev/null; then
    echo "WARNING: Flask not found in global Python. Attempting to install..."
    pip3 install -r requirements.txt
fi

echo "- Checking environment file..."
if [ ! -f ".env" ]; then
    echo "WARNING: .env file not found! Creating default..."
    echo "MONGODB_URI=mongodb://localhost:27017/vehicle_surveillance" > .env
    echo "TESSERACT_PATH=tesseract" >> .env
    echo ""
    echo "Please edit .env file with your MongoDB connection string if needed."
fi

echo ""
echo "[4/6] Testing Tesseract configuration..."
cd src
python3 test_complete_tesseract.py >/dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "WARNING: Tesseract test failed, but continuing..."
else
    echo "- Tesseract configuration verified"
fi

echo ""
echo "[5/6] Starting backend server..."
echo "[INFO] Backend server starting on http://localhost:5000"
echo "[INFO] Logs will be written to backend.log"
python3 server.py > "$PROJECT_ROOT/backend.log" 2>&1 &
BACKEND_PID=$!

echo ""
echo "[6/6] Starting frontend servers..."
cd "$PROJECT_ROOT/frontend"

echo "- Installing dependencies (if needed)..."
if [ ! -d "node_modules" ]; then
    echo "Installing frontend dependencies..."
    npm install
fi

echo "- Starting frontend proxy server (Node.js)..."
echo "[INFO] Frontend proxy server starting on http://localhost:5001"
# Ensure proxy .env exists for the Google API key
if [ ! -f ".env" ]; then
    echo "VITE_GOOGLE_API_KEY=your_key_here" > .env
    echo "WARNING: frontend/.env created. Please add your VITE_GOOGLE_API_KEY!"
fi

node server.js > "$PROJECT_ROOT/frontend_proxy.log" 2>&1 &
PROXY_PID=$!

echo "- Starting frontend development server (Vite)..."
echo "[INFO] Frontend dev server starting on http://localhost:5173"
npm run dev &
DEV_PID=$!

echo ""
echo "========================================"
echo "PIPELINE STARTED SUCCESSFULLY!"
echo "========================================"
echo ""
echo "Backend Server:      http://localhost:5000"
echo "Frontend Proxy:      http://localhost:5001"
echo "Frontend Dev Server: http://localhost:5173"
echo ""
echo "The pipeline is now running. Check the logs if needed:"
echo "- Backend: backend.log"
echo "- Proxy:   frontend_proxy.log"
echo ""
echo "Press Ctrl+C to stop all servers."

# Trap Ctrl+C to kill all background processes
trap "kill $BACKEND_PID $PROXY_PID $DEV_PID 2>/dev/null; echo -e '\nStopping pipeline...'; exit" INT TERM

# Wait for background processes
wait
