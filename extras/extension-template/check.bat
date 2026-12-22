@echo off
rem Looks for mistakes in the config files
cd /d "%~dp0"
where hemtt >nul 2>nul
if errorlevel 1 (
    echo HEMTT was not found. Install it with:  winget install BrettMayson.HEMTT
    echo Then close this window and start the file again.
    pause
    exit /b 1
)
hemtt check
pause
