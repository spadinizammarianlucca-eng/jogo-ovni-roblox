# M25 — Naves gigantes mais vezes

- **Issue:** #58
- **Branch:** `m25-naves-gigantes-mais-vezes`
- **PR:** #59 (`Closes #58`)
- **Status:** Concluída (aprovada e juntada em 2026-12-25)

## Resultado
Pedido do PO: ver o cargueiro e a nave gigante da União da Terra com mais frequência.

| | Antes | Agora |
|---|---|---|
| Espera no começo da rodada (as duas) | 40 s | 20 s |
| Cargueiro: invasores atrás | 60 pontos | 25 pontos |
| Cargueiro: vezes por rodada | 1 | até 2, com 30 s de descanso |
| Naves-mãe: União da Terra atrás | 60 pontos | 30 pontos |
| Naves-mãe: invasores atrás | 150 pontos | 80 pontos |

As naves-mãe continuam vindo uma vez por rodada, porque o destroço fica no chão até o fim. Os dois eventos nunca acontecem juntos.

## Testado
StyLua, Lune (189 de 189) e Rojo passaram no Windows.

No Roblox Studio (Windows), pelo Claude via MCP, com 1 jogador na União da Terra:
- **Jogo final, 2 rodadas seguidas:** nas duas vieram as naves-mãe (aos 22 segundos) e, depois, o cargueiro. Nunca juntos.
- **Cargueiro voltando:** numa cópia de teste em que os invasores sempre contam como perdendo, ele veio aos 20 segundos, foi embora aos 52 e voltou aos 82.
- Nenhum erro do jogo no Output.

## Não testado
- O cargueiro vindo 2 vezes no jogo final: nas 2 rodadas os invasores passaram na frente.
- Mais de um jogador de verdade, celular, controle e jogo publicado.

## Pendências
- Nenhuma. O PO aprovou os números; depois achou o cargueiro ainda raro, e a M26 mudou a regra dele.
