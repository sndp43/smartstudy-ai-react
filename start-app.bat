@echo off
setlocal enabledelayedexpansion
title SmartStudy AI Launcher
echo ===================================================
echo Starting SmartStudy AI (MySQL + Laravel API + React)
echo ===================================================

:: 1. Ensure MySQL is running on port 3306
netstat -ano | findstr /r /c:":3306 .*LISTENING" >nul 2>&1
if %errorlevel% neq 0 (
    echo [1/3] Starting MySQL service ^(SmartStudy-MySQL^)...
    schtasks /run /tn "SmartStudy-MySQL" >nul 2>&1
    if %errorlevel% neq 0 (
        if exist "C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysqld.exe" (
            powershell -NoProfile -WindowStyle Hidden -Command "Start-Process -WindowStyle Hidden -FilePath 'C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysqld.exe' -ArgumentList '--defaults-file=\"C:\laragon\bin\mysql\mysql-8.0.30-winx64\my.ini\"'"
        )
    )
    for /l %%i in (1,1,15) do (
        netstat -ano | findstr /r /c:":3306 .*LISTENING" >nul 2>&1
        if !errorlevel! equ 0 goto :mysql_ready
        timeout /t 1 >nul
    )
    echo [WARN] MySQL is still starting up on port 3306...
) else (
    echo [1/3] MySQL is already active on port 3306.
)
:mysql_ready

:: 2. Detect PHP from PATH or Laragon
set "PHP_CMD=php"
where php >nul 2>&1
if %errorlevel% neq 0 (
    if exist "C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64\php.exe" (
        set "PHP_CMD=C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64\php.exe"
    ) else if exist "C:\laragon\bin\php\php-8.1.10-Win32-vs16-x64\php.exe" (
        set "PHP_CMD=C:\laragon\bin\php\php-8.1.10-Win32-vs16-x64\php.exe"
    ) else (
        echo [ERROR] PHP was not found in PATH or Laragon default folder.
        echo Please ensure Laragon is installed or run via Laragon Terminal.
        pause
        exit /b 1
    )
)

:: 3. Start Laravel API (8000) if not already running
netstat -ano | findstr /r /c:":8000 .*LISTENING" >nul 2>&1
if %errorlevel% neq 0 (
    echo [2/3] Starting Laravel API backend on http://127.0.0.1:8000 ...
    start "SmartStudy API (Laravel)" /min cmd /k "cd /d "%~dp0apps\api-laravel" && "%PHP_CMD%" artisan serve --port=8000"
) else (
    echo [2/3] Laravel API is already running on port 8000.
)

:: 4. Start React Web Frontend (5173) if not already running
netstat -ano | findstr /r /c:":5173 .*LISTENING" >nul 2>&1
if %errorlevel% neq 0 (
    echo [3/3] Starting React Web Frontend on http://localhost:5173 ...
    start "SmartStudy Web (React)" /min cmd /k "cd /d "%~dp0apps\web" && npm run dev"
) else (
    echo [3/3] React Web Frontend is already running on port 5173.
)

echo.
echo ===================================================
echo Services ready:
echo   - MySQL DB:    127.0.0.1:3306
echo   - Laravel API: http://127.0.0.1:8000
echo   - Web App:     http://localhost:5173
echo ===================================================
echo Waiting for Web App to accept connections...

for /l %%i in (1,1,15) do (
    netstat -ano | findstr /r /c:":5173 .*LISTENING" >nul 2>&1
    if !errorlevel! equ 0 goto :open_browser
    timeout /t 1 >nul
)

:open_browser
start "" http://localhost:5173
exit /b 0
