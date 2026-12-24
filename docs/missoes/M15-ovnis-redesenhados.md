# M15 — OVNIs redesenhados

- **Issue:** #37
- **Branch:** `m15-ovnis-redesenhados` (contém a M14; juntar o PR #38 antes)
- **PR:** #39
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## Resultado
O PO achou os OVNIs feios e pouco realistas. Os 26 foram redesenhados, com desenho nosso.
- Blindagem em placas separadas, canos, antenas, turbinas e canhões.
- Cabeça menor, presa ao corpo; cascos e asas no lugar das caixas.
- Metal cor de aço, com partes claras e escuras.
- Vida, dano, velocidade, poder e caixa de colisão não mudaram.

Como foi feito:
- As peças novas estão em `arte/realista.py`; cada OVNI continua no seu `arte/grupo*.py`.
- As 78 malhas (3 por OVNI) foram enviadas à conta do PO, com autorização dele em 2026-12-24. Os números estão em `arte/malhas.json` e `src/shared/Config/Modelos.luau`. As antigas continuam na conta.
- Cada malha tem até 17.470 triângulos (limite do Roblox: 20 mil); cada OVNI tem de 11 mil a 36,5 mil.

## Testado
No Windows: StyLua, testes (Lune, 126/126) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Os 26 foram escolhidos um por um: nasceram com as três peças no lugar e no tamanho certos, e com a vida certa.
- Os 26 apareceram na luz do jogo. De perto, só alguns.
- Tela de escolha com os modelos novos (visto o grupo sem listra).
- Tiro e poder do Recruta funcionaram. A câmera continuou certa depois de uma explosão.
- Nenhum erro do jogo no Output.
- **Velocidade**, câmera parada, medições de 5 segundos no mesmo dia e computador: M13 25,2 / 26,4 / 26,0 quadros por segundo; M15 25,2 / 26,4 / 23,8; M15 com 8 OVNIs na tela 24,2 / 25,6. Quase igual. Na M13 o mesmo teste tinha dado de 50 a 57; a causa da diferença não foi descoberta, mas as duas versões ficaram iguais nela.

## Não testado
- O poder e o tiro dos outros 25 (o código deles não mudou).
- Celular, controle e computadores fracos.
- O jogo publicado e mais de um jogador.

## Pendências
- Nos cartões pequenos da escolha, os modelos ficam um pouco serrilhados.
- A cidade continua pesada: próxima missão.
