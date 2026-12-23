$root = 'D:\BRENO\MAVESTDigital\jogo'
$main = Join-Path $root 'Main.tscn'
$t = [IO.File]::ReadAllText($main)
if ($t -notmatch 'quest_forge') {
  $t = $t.Replace('load_steps=13', 'load_steps=14')
  $anchor = '[ext_resource path="res://scenes/HUD.tscn" type="PackedScene" id=7]'
  $t = $t.Replace($anchor, $anchor + "`r`n" + '[ext_resource path="res://scripts/quest_forge.gd" type="Script" id=8]')
  $t = $t.TrimEnd() + "`r`n`r`n[node name=`"QuestForge`" type=`"Spatial`" parent=`".`"]`r`nscript = ExtResource( 8 )`r`n"
  [IO.File]::WriteAllText($main, $t)
  Write-Output 'patched'
} else {
  Write-Output 'already-patched'
}
$readme = Join-Path $root 'README.md'
$r = [IO.File]::ReadAllText($readme)
if ($r -notmatch 'Passo 2') {
  Add-Content $readme ''
  Add-Content $readme '## Passo 2 (2026-12-20) - Quest dos Cristais da Forja'
  Add-Content $readme 'Colete os 3 cristais 3D low-poly (verde, roxo e dourado) andando ate eles. Objetivo no canto superior esquerdo. Mesa da forja no centro-norte do mapa. R reinicia. Assets nativos do Godot, sem download, leve para PC fraco.'
}
Select-String -Path $main -Pattern 'quest_forge|QuestForge|load_steps' | ForEach-Object { $_.Line }
