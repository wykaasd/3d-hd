@echo off
cd /d "%~dp0"
set "engine=%LOCALAPPDATA%\Programs\Godot\Godot_v4.8-stable_win64"
if not exist ".godot\imported\cloud_sect.png-*.ctex" "%engine%_console.exe" --headless --path . --import
start "" "%engine%.exe" --path . res://main.tscn -- --bridge-preview
