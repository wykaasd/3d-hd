@echo off
setlocal
cd /d "%~dp0"
set "engine=%GODOT_BIN%"
if not exist "%engine%" set "engine=%LOCALAPPDATA%\Programs\Godot\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" set "engine=.godot\bin\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" set "engine=Godot_v4.8-stable_win64.exe"
if not exist "%engine%" for %%G in (godot.exe godot4.exe Godot_v4.8-stable_win64.exe) do if not "%%~$PATH:G"=="" set "engine=%%~$PATH:G"
if not exist "%engine%" (
  echo Open luoxia.tscn in Godot 4.8 and press F6, or set GODOT_BIN to the editor executable.
  pause
  exit /b 1
)
set "needs_import="
for %%M in (luoxia tang_school estate tm_guard tm_smith tm_bow tang_mingwei tan_xianggui gu_jiacheng tan_bozhi) do if not exist ".godot\imported\%%M.glb-*.scn" set "needs_import=1"
if defined needs_import (
  start "" /wait "%engine%" --headless --path . --import
  if errorlevel 1 exit /b 1
)
if /I "%~1"=="--view" (
  start "" "%engine%" --path . res://luoxia/preview.tscn
) else (
  start "" "%engine%" --path . -- --ridge
)
