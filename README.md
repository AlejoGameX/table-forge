npm.cmd# TABLE FORGE — Passo 1

Protótipo vertical slice do universo **TABLE FORGE: DIVINE POSSESSES** (Caleu + IA Heart Fliper).
Godot 3.5.3, GLES2, visual 2.5D (sprites pixel-art billboard em mundo 3D), 960x540.

## Como abrir

1. Abra `C:\Users\BrenoNova\Documents\Godot_v3.5.3-stable_win64.exe\Godot_v3.5.3-stable_win64.exe`.
2. Em "Importar", selecione `D:\BRENO\MAVESTDigital\jogo\project.godot`.
3. Rode a cena principal `res://Main.tscn` (F6/F5).

Atalho: dê dois cliques em `tools\jogar.bat`.

## Controles

- **WASD / setas**: andar.
- **E**: falar com o NPC quando estiver perto (abre o balão, screen shake,
  partículas de brilho e squash do jogador).
- E novamente (ou andar para longe) fecha o balão.

## Conteúdo do Passo 1

- Câmera 3/4 em perspectiva (X = -45°, FOV 50), seguindo o jogador com lerp.
- Chão 30x30 com grama quadriculada procedural e paredes invisíveis.
- 4 árvores, 2 casas, jogador e NPC — todas as texturas geradas em runtime
  por `scripts/sprite_factory.gd` (sem assets externos, filtro nearest).
- Movimento KinematicBody com colisão, sombra falsa (blob), poeira nos passos,
  squash & stretch via Tween, NPC patrulhando, HUD com FPS e diálogo.

## Estrutura

```
project.godot
Main.tscn
scenes/  Player, NPC, Tree, House, HUD
scripts/ main, player, npc, camera_rig, hud, prop_sprite, sprite_factory
tools/   jogar.bat, run_import.bat, run_headless.bat
```

## Otimização

GLES2, sombras desligadas, sem GPUParticles, poucos nós, texturas pequenas
(32x32, 32x48, 64x64) e geração de textura apenas uma vez no `_ready`.

## Verificação

- Importação: Godot `--editor --quit` (ver `logs/import.log`).
- Execução: Godot `--no-window --quit-after 300` (ver `logs/headless.log`).

## Passo 2 (2026-12-20) - Quest dos Cristais da Forja
Colete os 3 cristais 3D low-poly (verde, roxo e dourado) andando ate eles. Objetivo no canto superior esquerdo. Mesa da forja no centro-norte do mapa. R reinicia. Assets nativos do Godot, sem download, leve para PC fraco.

Correcao 2026-12-20: camera estava +45 graus olhando o ceu (tela azul); corrigida para -45 em Main.tscn. Material da grama: specular -> metallic_specular (Godot 3). Titulo Passo 2. Prova: logs/diag.png + logs/diag.log (camera -45, player no centro 480,270, sem SCRIPT ERROR). Backup: backup-camera-2026-12-20.

## Personagens 3D (2026-12-20)
Caleu e Heart Fliper modelados em 3D low-poly nativo do Godot (primitivas, sem download) em scripts/character_3d.gd: cabeca, cabelo, tronco, bracos e pernas articulados. Caleu: jaqueta verde acido, faixa, cabelo espetado e mochila com cristal. Heart Fliper: manto e chapeu roxos, coracao dourado no peito. Animacao procedural: andar com balanco de bracos/pernas e giro pra direcao, idle com respiracao, NPC acena parado, squash mantido. Sprites antigos ocultos como fallback; sombra, colisao, dialogo e quest intactos. Prova: tools/Diag3D.tscn + logs/diag-3d.log/png (modelos 31/30 meshes, movimento, coleta 1/3 e dialogo OK, sem erro). Backup: backup-personagens3d-2026-12-20.

Chibi cartoon (2026-12-20): Caleu e Heart Fliper remodelados cabecudos tipo chibi, formas quadradas com cantos arredondados (malha gerada em character_3d.gd) e contorno preto definido estilo cartoon via shader de casca expandida. Identidade, animacao, quest e dialogo mantidos. Prova: logs/diag-3d.log/png sem erro (33/32 meshes, movimento, coleta 1/3, dialogo). Backup: backup-chibi-2026-12-20.

## Identidade visual definitiva (2026-12-20)
BrenC confirmou: "esse universo e assim". Chibi cabecudo, contorno preto
definido estilo cartoon e quadrados arredondados em TUDO: personagens,
casas, arvores, mesa da forja, cristais, chao, caminhos, praca, cerca,
postes, nuvens e HUD. Regra completa em IDENTIDADE_VISUAL.md. Mundo em
scripts/scenery_3d.gd, construtores compartilhados em
scripts/character_3d.gd, grama de quadrados arredondados em
sprite_factory.gd. Sprites antigos ocultos. Backup:
backup-mundo-chibi-2026-12-20.
