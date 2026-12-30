@echo off
setlocal
cd /d "%~dp0"
set "project=%~dp0tangmen_guiju\game"
set "engine=%GODOT_BIN%"
if not exist "%engine%" set "engine=%LOCALAPPDATA%\Programs\Godot\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" set "engine=%~dp0.godot\bin\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" set "engine=%~dp0Godot_v4.8-stable_win64.exe"
if not exist "%engine%" for %%G in (godot.exe godot4.exe Godot_v4.8-stable_win64.exe) do if not "%%~$PATH:G"=="" set "engine=%%~$PATH:G"
if not exist "%engine%" (
  echo Set GODOT_BIN to Godot 4.8 or open tangmen_guiju\game\project.godot in the editor.
  pause
  exit /b 1
)
start "" /wait "%engine%" --headless --path "%project%" --import
if errorlevel 1 (
  echo Godot could not import the Tangmen Guiju project.
  pause
  exit /b 1
)
start "" /wait "%engine%" --path "%project%" %*
exit /b %errorlevel%
