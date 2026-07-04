@echo off
chcp 65001 >nul 2>&1

echo Stopping server...

for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8000" ^| findstr "LISTENING"') do (
    taskkill /F /PID %%a >nul 2>&1
    echo Stopped process %%a
)

echo Server stopped.
pause
