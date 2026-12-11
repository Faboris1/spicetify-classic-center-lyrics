@echo off
chcp 65001 >nul
title Spotify Classic Center Lyrics - Installer

set "LOCAL_SCRIPT=%~dp0scripts\install.ps1"
set "REMOTE_URL=https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1"

if exist "%LOCAL_SCRIPT%" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%LOCAL_SCRIPT%" -Local -NoPause
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "iwr -useb '%REMOTE_URL%' | iex"
)

echo.
pause
