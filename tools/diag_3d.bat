@echo off
cd /d D:\BRENO\MAVESTDigital\jogo
"C:\Users\BrenoNova\Documents\Godot_v3.5.3-stable_win64.exe\Godot_v3.5.3-stable_win64.exe" --path D:\BRENO\MAVESTDigital\jogo res://tools/Diag3D.tscn > logs\diag-3d.log 2>&1
echo DONE %ERRORLEVEL% >> logs\diag-3d.log
