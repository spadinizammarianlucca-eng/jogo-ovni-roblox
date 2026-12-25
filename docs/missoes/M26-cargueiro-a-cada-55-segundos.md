# M26 — Cargueiro a cada 55 segundos

- **Issue:** #60
- **Branch:** `m26-cargueiro-a-cada-55-segundos`
- **PR:** #61 (`Closes #60`)
- **Status:** Concluída (aprovada e juntada em 2026-12-25)

## Resultado
Pedido do PO: o cargueiro quase nunca aparecia; ele deve vir a cada 55 segundos.

**Causa:** ele só vinha quando os invasores estavam 25 pontos ou mais atrás.

**Agora:** vem pelo relógio da rodada, sem depender dos pontos: aos 20, 75 e 130 segundos. Se as naves-mãe estiverem lutando na hora, ele vem logo que elas terminarem, e a vez seguinte não atrasa. Os dois eventos continuam sem acontecer juntos.

## Testado
StyLua, Lune (190 de 190) e Rojo passaram no Windows.

No Roblox Studio (Windows), pelo Claude via MCP, com 1 jogador parado na União da Terra:
- **Uma rodada inteira medida:** o cargueiro chegou aos 20, 94 e 130 segundos. A segunda vez esperou as naves-mãe, que lutaram dos 52 aos 94.
- **A rodada anterior, medida só a partir dos 101 segundos:** o cargueiro estava lá e chegou de novo aos 130.
- Nenhum erro do jogo no Output.

## Não testado
- Mais de um jogador de verdade, celular, controle e jogo publicado.
- Se a União da Terra ainda consegue ganhar com jogadores ativos.

## Pendências
- **Equilíbrio:** o cargueiro só ajuda os invasores, mesmo quando já estão ganhando. Nas 2 rodadas, com o jogador parado, eles terminaram na frente: 1315 a 818 na primeira, e 1415 a 883 na segunda, aos 162 segundos. Sugestão ao PO: um cargueiro da União da Terra.
- O PO escolheu o cargueiro da União da Terra como próxima missão (M27).
