@echo off
setlocal
cd /d "%~dp0"

set "CLIENT_EXE=%CD%\dist-electron-local\win-unpacked\Launcher.exe"
if /i not "%~1"=="--rebuild" if exist "%CLIENT_EXE%" goto :launch

if not exist "package.json" (
    echo [ERROR] Balok package.json was not found.
    goto :fail
)
if not exist "package-lock.json" (
    echo [ERROR] Balok package-lock.json was not found.
    goto :fail
)
where node >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js is not installed or is not on PATH.
    echo Install Node.js 22 or newer, then reopen this script.
    goto :fail
)
where npm >nul 2>&1
if errorlevel 1 (
    echo [ERROR] npm was not found. Reinstall Node.js with npm included.
    goto :fail
)

REM A normal launch needs no npm command. Repair/build only when the packaged
REM local client is missing, or when this script is called with --rebuild.
call :needs_repair
if errorlevel 1 goto :install_deps
goto :build

:install_deps
echo.
echo [SETUP] Repairing Balok dependencies automatically...
call npm install --no-audit --no-fund
if errorlevel 1 goto :install_failed
if not exist "node_modules\electron\path.txt" call npm rebuild electron --no-audit --no-fund
if errorlevel 1 goto :install_failed
if not exist "node_modules\.bin\vite.cmd" goto :install_failed
if not exist "node_modules\.bin\electron-builder.cmd" goto :install_failed
goto :build

:needs_repair
if not exist "node_modules\.bin\vite.cmd" exit /b 1
if not exist "node_modules\.bin\electron-builder.cmd" exit /b 1
if not exist "node_modules\electron\path.txt" exit /b 1
exit /b 0

:build
echo.
echo [BUILD] Building the Balok desktop client...
call npm run build:local
if errorlevel 1 (
    echo [ERROR] Balok build failed.
    goto :fail
)
if not exist "%CLIENT_EXE%" (
    echo [ERROR] Build finished but Launcher.exe was not found:
    echo         %CLIENT_EXE%
    goto :fail
)

:launch
echo [OK] Starting Balok...
start "" /D "%CD%\dist-electron-local\win-unpacked" "%CLIENT_EXE%"
exit /b 0

:install_failed
echo [ERROR] Dependency installation failed. Check your internet connection and retry.
goto :fail

:fail
echo.
pause
exit /b 1
