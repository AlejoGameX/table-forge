@echo off
cd /d D:\BRENO\MAVESTDigital\jogo
if not exist D:\BRENO\MAVESTDigital\jogo\logs mkdir D:\BRENO\MAVESTDigital\jogo\logs
"C:\Users\BrenoNova\Documents\Godot_v3.5.3-stable_win64.exe\Godot_v3.5.3-stable_win64.exe" --path D:\BRENO\MAVESTDigital\jogo --no-window --quit-after 300 > D:\BRENO\MAVESTDigital\jogo\logs\headless.log 2>&1
echo EXITCODE:%ERRORLEVEL%>> D:\BRENO\MAVESTDigital\jogo\logs\headless.log
