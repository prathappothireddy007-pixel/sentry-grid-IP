@echo off
title SentryGrid Database Initializer
cd /d "%~dp0"

echo ====================================================================
echo   SentryGrid - Database Initialization
echo ====================================================================
echo.

set "PYCMD=python"
python --version >nul 2>&1
if errorlevel 1 (
    py -3 --version >nul 2>&1
    if not errorlevel 1 (
        set "PYCMD=py -3"
    ) else (
        echo [ERROR] Python not found in PATH.
        pause
        exit /b 1
    )
)

if exist "venv\Scripts\activate.bat" (
    call "venv\Scripts\activate.bat"
)
if exist "..\venv\Scripts\activate.bat" (
    call "..\venv\Scripts\activate.bat"
)

%PYCMD% init_db.py
echo.
pause
