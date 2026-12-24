# M24 — A batalha das naves-mãe

- **Issue:** #56
- **Branch:** `m24-naves-mae`
- **PR:** ainda não aberto
- **Status:** Em andamento: falta enviar o modelo da nave-mãe da Terra ao Roblox

## Resultado
- Quando uma equipe está perdendo por bastante, a nave-mãe dela chega por warp e atira nos inimigos. Depois chega a da outra equipe, a primeira liga um escudo, saem navezinhas e vem o laser gigante.
- O escudo quebra, a nave explode e cai na cidade. O destroço fica até a rodada acabar.
- A equipe atacada pode salvar a sua nave-mãe: precisa destruir a inimiga antes do laser.
- Vale para os dois lados. No máximo uma vez por rodada, e nunca junto com o cargueiro.
- Nave nova: o Encouraçado, nave-mãe da Terra (`arte/encouracado.py`, desenho nosso).

## Testado
No Roblox Studio (Windows), pelo Claude via MCP, com 1 jogador, em cópias só de teste em que a batalha vem sempre. No lugar do Encouraçado, foi usado o modelo do Comandante.
- **Terra perdendo a nave-mãe:** todas as fases vistas na tela. O cargueiro só veio depois, com o destroço no chão. Na rodada seguinte nada sobrou, e a batalha veio de novo.
- **Invasores salvando a deles:** o jogador atirou na nave-mãe inimiga, ela caiu antes do laser e ele ganhou 100 pontos.
- **Peso:** entre 50 e 56 quadros por segundo no começo, e entre 40 e 43 do laser em diante. O fogo e a fumaça do destroço não mudaram o número (40 com e sem).
- Nenhum erro do jogo no Output.

Depois desses testes mudaram a vida da nave (600 para 800) e o lugar da barra de vida e da placa na tela.

## Não testado
- A versão final, com o Encouraçado e os números finais.
- Mais de um jogador de verdade.
- Celular, controle e jogo publicado.

## Pendências
- Permissão do PO para enviar as 3 malhas do Encouraçado.
- PO jogar e aprovar os números.
