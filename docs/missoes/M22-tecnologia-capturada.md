# M22 — Tecnologia capturada

- **Issue:** #52
- **Branch:** `m22-tecnologia-capturada`
- **PR:** aberto (`Closes #52`)
- **Status:** Esperando a aprovação do PO

## Resultado
- Invasores derrubados soltam pedaços; as naves da União da Terra pegam voando até eles.
- 3 níveis de tecnologia por rodada: mais dano e mais vida para toda a equipe.
- Barra de tecnologia e aviso de nível novo para as duas equipes; marcas nos pedaços para quem pode pegar.

## Testado
No Windows: StyLua, testes (Lune, 163/163) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador controlado por um script de mira ruim:
- Pedaços desenhados, com marca para a Terra e sem marca para os Invasores.
- O jogador e as naves do computador pegaram pedaços; nenhuma do computador pegou antes de 4 segundos.
- Níveis 1 e 2: a vida do Guardião foi de 110 para 126 e 143, e a das naves do computador também subiu.
- Aviso verde para a Terra e vermelho para os Invasores.
- Na rodada seguinte: 0 pedaços, nível 0 e vida normal.
- Três rodadas até o placar (Invasores × Terra): 655 × 747 (antes da espera de 4 s), 600 × 885 e 775 × 1103. Nas três a Terra venceu e chegou ao nível 2.
- Quadros por segundo durante as rodadas: entre 44 e 58, a mesma faixa das rodadas da M21 neste computador. Não houve comparação lado a lado.
- Nenhum erro do jogo no Output na versão final.

## Não testado
- Nível 3 no jogo (só as contas, no Lune) e o dano maior medido em jogo.
- Mais de um jogador de verdade.
- Celular, controle e jogo publicado.

## Pendências
- PO jogar e aprovar os números. A Terra venceu as três rodadas de teste: se parecer fácil demais, diminuir o ganho por nível.
