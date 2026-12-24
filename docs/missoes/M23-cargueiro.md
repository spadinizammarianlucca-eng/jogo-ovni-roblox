# M23 — O cargueiro dos invasores

- **Issue:** #54
- **Branch:** `m23-cargueiro`
- **PR:** aberto (`Closes #54`)
- **Status:** Esperando a aprovação do PO

## Resultado
- Quando os invasores estão perdendo, um cargueiro gigante chega por warp, ataca com 3 lasers contínuos, abre os portões de cima, solta 10 navezinhas e vai embora por warp.
- Avisos para as duas equipes e uma seta na tela apontando para ele.
- Nenhum modelo novo foi enviado ao Roblox: ele usa o do OVNI Cargueiro, com portões montados no jogo.

## Testado
No Windows: StyLua, testes (Lune, 174/174) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador parado:
- **Versão final, como Invasores:** com 135 × 229, o cargueiro veio sozinho e passou pelas quatro fases. A Terra venceu por 1337 × 905. Entre 45 e 55 quadros por segundo.
- **Primeira versão, como Terra:** os invasores estavam na frente a rodada toda (terminou 955 × 740), e ele não veio, como devia.
- **Cópias só de teste, em que ele vem sempre, dos dois lados:** warp, lasers, portões e enxame vistos na tela; navezinhas derrubadas; na rodada seguinte, nada sobrou.
- **Peso:** na primeira versão, o jogo caía de 51 para cerca de 40 quadros por segundo com o enxame. As navezinhas ficaram sem sombra e sem propulsor, e o jogo passou a ficar entre 42 e 53.
- **Força:** na primeira versão os lasers davam uns 220 pontos em 14 segundos. O dano em prédios e a força do enxame diminuíram; na cópia de teste seguinte, os lasers renderam 50.
- Nenhum erro do jogo no Output.

## Não testado
- Jogador se mexendo para escapar dos lasers e derrubando navezinhas de propósito.
- Mais de um jogador de verdade.
- Celular, controle e jogo publicado.

## Pendências
- PO jogar e aprovar os números.
