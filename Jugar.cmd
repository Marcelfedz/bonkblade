@echo off
rem Doble clic para jugar. Usa Godot 4.8 de ..\tools\godot, o el que haya en el PATH como "godot".
cd /d "%~dp0"
set "G=..\tools\godot\Godot_v4.8-stable_win64.exe"
if not exist "%G%" set "G=godot"
if not exist .godot start /wait "" "%G%" --headless --import
start "" "%G%" --path . --maximized
