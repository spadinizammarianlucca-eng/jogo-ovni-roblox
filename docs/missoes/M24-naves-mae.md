# M24 — A batalha das naves-mãe

- **Issue:** #56
- **Branch:** `m24-naves-mae`
- **PR:** #57 (`Closes #56`)
- **Status:** Concluída (aprovada pelo PO em 2026-12-25)

## Resultado
- Quando uma equipe está perdendo por bastante, a nave-mãe dela chega por warp e atira nos inimigos. Depois chega a da outra equipe, a primeira liga um escudo, saem navezinhas e vem o laser gigante.
- O escudo quebra, a nave explode e cai na cidade. O destroço fica até a rodada acabar.
- A equipe atacada pode salvar a sua nave-mãe: precisa destruir a inimiga antes do laser.
- Vale para os dois lados. No máximo uma vez por rodada, e nunca junto com o cargueiro.
- Nave nova: o Encouraçado, nave-mãe da Terra (`arte/encouracado.py`, desenho nosso). As 3 malhas foram enviadas à conta do PO, com a permissão dele.

## Testado
StyLua, Lune (188 de 188) e Rojo passaram no Windows.

No Roblox Studio (Windows), pelo Claude via MCP, com 1 jogador, o Encouraçado e os números finais:
- **Terra perdendo a nave-mãe** (cópia de teste em que a batalha vem sempre): todas as fases aconteceram; o laser sai da boca da nave certa e o destroço aparece entre os prédios.
- **Invasores salvando a deles** (cópia de teste): com um OVNI grátis atirando sem parar, a nave-mãe inimiga caiu em cerca de 9 segundos, pouco antes do laser, e a equipe foi salva. A barra de vida e a placa não ficam mais uma em cima da outra.
- **Jogo final, sem mudar nada:** 2 rodadas seguidas. Na primeira só veio o cargueiro, porque a diferença só ficou grande perto do fim. Na segunda vieram o cargueiro e, depois que ele foi embora, a batalha. O destroço sumiu na rodada seguinte.
- Nenhum erro do jogo no Output.

Antes, com o modelo do Comandante no lugar do Encouraçado: entre 50 e 56 quadros por segundo no começo da batalha, e entre 40 e 43 do laser em diante.

Com o Encouraçado o computador estava ocupado com outros programas: entre 21 e 29 quadros por segundo. No mesmo momento, a versão da M23, sem batalha, fez 28.

## Não testado
- Velocidade do Encouraçado com o computador livre.
- Mais de um jogador de verdade.
- Celular, controle e jogo publicado.

## Pendências
- Nenhuma. O PO aprovou os números.
