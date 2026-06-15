@echo off
title Hermes Workspace Launcher
echo.
echo  === Hermes Workspace Launcher ===
echo.

:: Mata processos antigos
echo [1/4] Limpando processos antigos...
taskkill /F /FI "WINDOWTITLE eq Hermes Dashboard*" >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8642 .*LISTENING"') do taskkill /F /PID %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":9119 .*LISTENING"') do taskkill /F /PID %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3000 .*LISTENING"') do taskkill /F /PID %%a >nul 2>&1
timeout /t 2 /nobreak >nul

:: Inicia Gateway (API 8642 + Dashboard 9119)
echo [2/4] Iniciando Gateway (8642) + Dashboard (9119)...
start "Hermes Gateway" /MIN cmd /c "hermes gateway run -v"

:: Espera gateway subir
echo      Aguardando gateway...
:wait_gateway
timeout /t 1 /nobreak >nul
curl -s http://127.0.0.1:8642/health >nul 2>&1
if errorlevel 1 goto wait_gateway
echo      Gateway OK!

:: Inicia Dashboard
echo [3/4] Iniciando Dashboard (9119)...
start "Hermes Dashboard" /MIN cmd /c "hermes dashboard --port 9119 --host 127.0.0.1 --no-open --skip-build"

:: Espera dashboard subir
:wait_dashboard
timeout /t 1 /nobreak >nul
curl -s http://127.0.0.1:9119/ >nul 2>&1
if errorlevel 1 goto wait_dashboard
echo      Dashboard OK!

:: Inicia Workspace UI (3000)
echo [4/4] Iniciando Workspace UI (3000)...
cd /d "%USERPROFILE%\hermes-workspace"
start "Hermes Workspace UI" cmd /c "pnpm dev"

:: Espera workspace subir
:wait_workspace
timeout /t 1 /nobreak >nul
curl -s http://localhost:3000 >nul 2>&1
if errorlevel 1 goto wait_workspace

:: Abre browser
echo.
echo  === Tudo online! ===
echo     Gateway:   http://127.0.0.1:8642
echo     Dashboard: http://127.0.0.1:9119
echo     Workspace: http://localhost:3000
echo.
echo  Abrindo browser...
timeout /t 2 /nobreak >nul
start http://localhost:3000
echo.
echo  Pressione qualquer tecla para encerrar TUDO...
pause >nul

:: Cleanup ao sair
echo.
echo  Encerrando servicos...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8642 .*LISTENING"') do taskkill /F /PID %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":9119 .*LISTENING"') do taskkill /F /PID %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3000 .*LISTENING"') do taskkill /F /PID %%a >nul 2>&1
echo  Tudo encerrado. Ate logo!
timeout /t 2 /nobreak >nul
