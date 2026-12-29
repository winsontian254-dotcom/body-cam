@echo off
rem LIVE FIRE: double-click to play from this folder. Browsers will not run the game from index.html opened directly,
rem so this starts a small local web server and opens the game in your browser. Close this window to stop it.
title LIVE FIRE
cd /d "%~dp0"
where node >nul 2>nul
if %errorlevel%==0 (
  node tools\serve.mjs 8080 --open
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\serve.ps1
)
if errorlevel 1 pause
