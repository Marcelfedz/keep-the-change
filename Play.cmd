@echo off
rem Double click to play. Uses Godot 4.8 from ..\tools\godot, or the "godot" in your PATH.
cd /d "%~dp0"
set "G=..\tools\godot\Godot_v4.8-stable_win64.exe"
if not exist "%G%" set "G=godot"
if not exist .godot start /wait "" "%G%" --headless --import
start "" "%G%" --path . --maximized
