# TABLE FORGE — Identidade visual definitiva

Decisão do BrenC em 2026-12-20, depois de ver os personagens remodelados:
**"esse universo é assim"**.

## A regra

O universo TABLE FORGE é, em tudo e sem exceção de estilo:

1. **Chibi cabeçudo** — proporções gordinhas e exageradas: cabeça gigante
   nos personagens; casas baixinhas com telhado enorme; árvores de tronco
   curto e copa gigante; objetos grandes, legíveis e simpáticos.
2. **Contorno definido estilo cartoon** — silhueta preta grossa ao redor de
   cada peça (shader de casca expandida no Godot 3.5, em
   `scripts/character_3d.gd`), painéis de HUD com borda preta grossa.
3. **Quadrados arredondados** — a forma base de tudo é o quadrado/cubo com
   cantos arredondados: corpos, casas, copas, pedras do caminho, praça,
   cerca, postes, nuvens e até os quadrados da grama.

## Onde vale

Personagens (Caleu e Heart Fliper), casas, árvores, mesa da forja,
cristais, chão/plataforma, caminhos, praça, cerca, postes de luz, placa,
arbustos, pedras, caixas, barris, nuvens e HUD.

Todo elemento novo do jogo nasce nesse estilo. Elemento fora do estilo é
erro de produção e volta para remodelar, igual à régua anti-erro dos
agentes. Cores da casa: verde ácido, roxo elétrico e dourado sobre o
cartoon, sem infantilizar a identidade MAVEST.

## Implementação

- `scripts/character_3d.gd` — malha de quadrado arredondado, material com
  contorno cartoon e construtores compartilhados (`_rbox`, `_sphere`,
  `_cone`, `_prism`), usados por personagens, cenário e quest.
- `scripts/scenery_3d.gd` — mundo, casas, árvores e urbanismo.
- `scripts/quest_forge.gd` — cristais e mesa da forja no mesmo estilo.
- `scripts/sprite_factory.gd` — grama de quadrados arredondados.
- Assets nativos do Godot 3.5, sem download, leves para PC fraco.
