@echo off
chcp 65001 >nul
title Spotify Classic Center Lyrics - Installer

set "LOCAL_SCRIPT=%~dp0scripts\install.ps1"
set "REMOTE_URL=https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1"

if exist "%LOCAL_SCRIPT%" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%LOCAL_SCRIPT%" -Local -NoPause
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$f = Join-Path $env:TEMP 'classic-center-lyrics-install.ps1'; try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri '%REMOTE_URL%' -OutFile $f; & $f -NoPause } finally { if ($f -and [System.IO.File]::Exists($f)) { try { [System.IO.File]::Delete($f) } catch {} } }"
)

echo.
pause
