@echo off
title SmartKasir Web Server
echo ==================================================
echo   Menjalankan Server Web SmartKasir (P13)...
echo.
echo   PENTING:
echo   JANGAN TUTUP JENDELA INI SELAMA MEMBUKA WEB!
echo ==================================================
cd /d "%~dp0"

if exist "C:\Python314\python.exe" (
    "C:\Python314\python.exe" server.py
    goto end
)

where python >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    python server.py
    goto end
)

where py >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    py server.py
    goto end
)

echo [INFO] Python tidak terdeteksi di PATH, mencoba via Flutter Chrome...
start "" http://localhost:8080
flutter run -d chrome --web-port=8080

:end
pause
