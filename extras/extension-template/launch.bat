@echo off
rem Builds the mod and starts Arma 3 with the test mission
cd /d "%~dp0"
where hemtt >nul 2>nul
if errorlevel 1 (
    echo HEMTT was not found. Install it with:  winget install BrettMayson.HEMTT
    echo Then close this window and start the file again.
    pause
    exit /b 1
)
hemtt launch
pause
