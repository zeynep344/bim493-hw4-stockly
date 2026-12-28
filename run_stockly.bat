@echo off
cd /d "%~dp0"

where flutter >nul 2>&1
if errorlevel 1 (
    echo Flutter not found. Install Flutter and add it to PATH.
    pause
    exit /b 1
)

echo Installing dependencies...
call flutter pub get
if errorlevel 1 (
    echo Dependency installation failed.
    pause
    exit /b 1
)

echo.
echo Open http://127.0.0.1:8080 in your browser.
echo Keep this window open while using Stockly.
echo.

call flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
pause
