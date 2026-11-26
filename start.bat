@echo off
title SentryGrid - Emergency Response System
cd /d "%~dp0"

echo ====================================================================
echo   SentryGrid - Real-Time Disaster Alert and Emergency Response
echo   CSA4310: Internet Programming Capstone Project
echo ====================================================================
echo.

:: 1. Check Python installation
set "PYCMD=python"
python --version >nul 2>&1
if errorlevel 1 (
    py -3 --version >nul 2>&1
    if not errorlevel 1 (
        set "PYCMD=py -3"
    ) else (
        echo [ERROR] Python is not installed or not in your PATH.
        echo Please install Python 3.9+ from: https://www.python.org/downloads/
        echo Make sure to check the box "Add Python to PATH" during installation.
        echo.
        pause
        exit /b 1
    )
)

for /f "tokens=*" %%i in ('%PYCMD% --version') do set "PYTHON_VER=%%i"
echo [*] Detected Python: %PYTHON_VER%

:: 2. Check and activate Virtual Environment if present
if exist "venv\Scripts\activate.bat" (
    echo [*] Activating virtual environment: venv
    call "venv\Scripts\activate.bat"
)
if exist "..\venv\Scripts\activate.bat" (
    echo [*] Activating virtual environment: ..\venv
    call "..\venv\Scripts\activate.bat"
)

:: 3. Check for .env file and create from template if missing
if not exist ".env" (
    if exist ".env.example" (
        echo [*] Creating .env configuration from .env.example...
        copy ".env.example" ".env" >nul
    )
)

:: 4. Verify required dependencies
echo [*] Checking dependencies...
%PYCMD% -c "import flask, mysql.connector, dotenv, werkzeug" >nul 2>&1
if errorlevel 1 (
    echo [*] Installing required packages from requirements.txt...
    %PYCMD% -m pip install -r requirements.txt
    if errorlevel 1 (
        echo [WARNING] Some dependencies could not be installed. Attempting to start anyway...
    )
) else (
    echo [OK] All required dependencies are ready.
)

:: Check for optional command-line switches
if /i "%1"=="init" goto do_init
if /i "%1"=="db" goto do_init
if /i "%1"=="--init-db" goto do_init
if /i "%1"=="test" goto do_test
if /i "%1"=="--test" goto do_test
goto start_server

:do_init
echo.
echo [*] Initializing SentryGrid database...
%PYCMD% init_db.py
echo.
goto start_server

:do_test
echo.
echo [*] Running automated tests...
%PYCMD% test_all_features.py
echo.
echo Press any key to start the server...
pause >nul
goto start_server

:start_server
:: 5. Launch default browser in background after 2 seconds
start "" /b cmd /c "ping -n 3 127.0.0.1 >nul && start http://localhost:5000"

:: 6. Display server banner and start Flask application
echo.
echo ====================================================================
echo   Server is running at: http://localhost:5000
echo.
echo   Default Demo Accounts:
echo     - Primary Admin: 192411184   / katam@123
echo     - System Admin:  admin       / admin123
echo     - Responder:     responder1  / resp123
echo     - Citizen:       citizen1    / citizen123
echo.
echo   Press Ctrl+C in this window to stop the server.
echo ====================================================================
echo.

%PYCMD% app.py
if errorlevel 1 (
    echo.
    echo [ERROR] The application stopped unexpectedly with errorlevel %errorlevel%.
)

echo.
echo SentryGrid server has stopped.
pause
