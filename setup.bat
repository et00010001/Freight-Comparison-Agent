@echo off
chcp 65001 >nul 2>&1
title Freight Agent Setup

echo ============================================================
echo   Freight Comparison Agent - Setup
echo ============================================================
echo.

:: Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Please install Python 3.9+
    echo         https://www.python.org/downloads/
    pause
    exit /b 1
)
echo [1/6] Python ready

:: Check Node.js
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js not found. Please install Node.js 18+
    echo         https://nodejs.org/
    pause
    exit /b 1
)
echo [2/6] Node.js ready

:: Create virtual env
if not exist ".venv" (
    echo [3/6] Creating Python virtual environment...
    python -m venv .venv
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to create virtual environment
        pause
        exit /b 1
    )
) else (
    echo [3/6] Virtual environment already exists, skip
)

:: Install Python deps
echo [4/6] Installing Python dependencies...
.venv\Scripts\python.exe -m pip install -r requirements.txt -q
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install Python dependencies
    pause
    exit /b 1
)
echo        Python dependencies installed

:: Install frontend deps + build
echo [5/6] Installing frontend dependencies and building...
cd frontend
call npm install --silent 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install frontend dependencies
    cd ..
    pause
    exit /b 1
)
call npm run build --silent 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Frontend build failed
    cd ..
    pause
    exit /b 1
)
cd ..
echo       Frontend build complete

:: Init database
echo [6/6] Initializing database...
cd backend
..\.venv\Scripts\python.exe init_db.py
if %errorlevel% neq 0 (
    echo [WARN] Database init failed, will use CSV on first run
)
cd ..

:: Check .env
if not exist ".env" (
    echo.
    echo [INFO] .env not found, copied from .env.example
    copy .env.example .env >nul
    echo        Please edit .env and set DASHSCOPE_API_KEY
)

echo.
echo ============================================================
echo   Setup complete!
echo.
echo   First-time setup:
echo     1. Edit .env file in project root
echo     2. Set DASHSCOPE_API_KEY=your_api_key
echo        (or configure via web UI after launch)
echo.
echo   Next: double-click start.bat
echo   URL:  http://localhost:8000
echo ============================================================
pause
