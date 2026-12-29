@echo off
cd /d "%~dp0"
set "engine=%LOCALAPPDATA%\Programs\Godot\Godot_v4.8-stable_win64"
if not exist "%engine%.exe" (
 echo Open project.godot in Godot 4.8 to play.
 pause
 exit /b 1
)
if not exist ".godot\uid_cache.bin" "%engine%_console.exe" --headless --path . --import
start "" "%engine%.exe" --path .
