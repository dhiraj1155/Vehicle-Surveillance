#!/bin/bash

# Advanced Vehicle Surveillance System - Unified Startup Script

# 1. Colors for better visibility
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Starting Advanced Vehicle Surveillance System...${NC}"

# 2. Check for MongoDB (Required)
if ! command -v mongosh &> /dev/null && ! command -v mongo &> /dev/null; then
    echo -e "${RED}⚠️ MongoDB shell (mongosh) not found. Please ensure MongoDB is installed.${NC}"
fi

# Try to check if MongoDB is running
if pgrep -x "mongod" > /dev/null; then
    echo -e "${GREEN}✅ MongoDB is running.${NC}"
else
    echo -e "${RED}❌ MongoDB is NOT running. Attempting to start via brew...${NC}"
    brew services start mongodb-community@7.0 || echo -e "${RED}Failed to start MongoDB. Please start it manually.${NC}"
fi

# 3. Start Backend
echo -e "${BLUE}📡 Starting Backend Server...${NC}"
cd "backend/src"
python3 server.py > ../../backend.log 2>&1 &
BACKEND_PID=$!
cd ../..

# 4. Start Frontend
echo -e "${BLUE}💻 Starting Frontend Application...${NC}"
cd "frontend"
npm run dev

# 5. Cleanup on exit
trap "kill $BACKEND_PID; echo -e '${BLUE}👋 Shutting down...${NC}'; exit" INT TERM
