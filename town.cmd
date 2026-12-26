@echo off
setlocal
cd /d "%~dp0"
set "engine=%GODOT_BIN%"
if not exist "%engine%" set "engine=%LOCALAPPDATA%\Programs\Godot\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" set "engine=.godot\bin\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" for %%G in (godot.exe godot4.exe Godot_v4.8-stable_win64.exe) do if not "%%~$PATH:G"=="" set "engine=%%~$PATH:G"
if not exist "%engine%" (
  echo Open qinghe.tscn in Godot 4.8 and press F6 or set GODOT_BIN to your editor executable.
  pause
  exit /b 1
)
if not exist ".godot\uid_cache.bin" (
  start "" /wait "%engine%" --headless --path . --import
  if errorlevel 1 exit /b 1
)
if /i "%~1"=="--view" (
  start "" "%engine%" --path . res://qinghe.tscn
) else (
  start "" "%engine%" --path . -- --town
)
