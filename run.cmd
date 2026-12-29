@echo off
setlocal
cd /d "%~dp0"
set "engine=%GODOT_BIN%"
if not exist "%engine%" set "engine=%LOCALAPPDATA%\Programs\Godot\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" set "engine=.godot\bin\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" for %%G in (godot.exe godot4.exe Godot_v4.8-stable_win64.exe) do if not "%%~$PATH:G"=="" set "engine=%%~$PATH:G"
if not exist "%engine%" (
  echo Open project.godot in Godot 4.8 or set GODOT_BIN to your Godot executable.
  pause
  exit /b 1
)
set "needs_import="
if not exist ".godot\imported\pharmacy.png-*.ctex" set "needs_import=1"
for %%M in (models\yunxiu_*.glb) do if not exist ".godot\imported\%%~nxM-*.scn" set "needs_import=1"
for %%T in (yunxiu\seal.png xianxia\*.png yunxiu\cast\*.png yunxiu\swatch\*.png yunxiu\grove\*.png trails\plates\*.png pixel\*.png) do if not exist ".godot\imported\%%~nxT-*.ctex" set "needs_import=1"
if defined needs_import (
  start "" /wait "%engine%" --headless --path . --import
  if errorlevel 1 exit /b 1
)
start "" "%engine%" --path . %*
