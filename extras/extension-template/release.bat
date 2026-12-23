@echo off
rem Builds and signs the finished mod, in the folder .hemttout\release and as a zip file in releases
cd /d "%~dp0"
where hemtt >nul 2>nul
if errorlevel 1 (
    echo HEMTT was not found. Install it with:  winget install BrettMayson.HEMTT
    echo Then close this window and start the file again.
    pause
    exit /b 1
)
hemtt release
pause
