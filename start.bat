@echo off
chcp 65001 >nul 2>&1
title Freight Comparison Agent

echo ============================================================
echo   Freight Comparison Agent
echo   http://localhost:8000
echo ============================================================
echo.

:: Check venv
if not exist ".venv\Scripts\python.exe" (
    echo [ERROR] Virtual environment not found. Please run setup.bat first.
    pause
    exit /b 1
)

:: Check port
netstat -ano 2>nul | findstr ":8000" | findstr "LISTENING" >nul
if %errorlevel% equ 0 (
    echo [ERROR] Port 8000 is already in use.
    echo        Check: netstat -ano ^| findstr ":8000"
    pause
    exit /b 1
)

:: Start backend
echo Starting server...
cd backend
start "" http://localhost:8000
..\.venv\Scripts\python.exe -m uvicorn main:app --host 0.0.0.0 --port 8000

cd ..
echo.
echo Server stopped. Press Ctrl+C to stop anytime.
pause
