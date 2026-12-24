# M21 — A batalha entre as equipes

- **Issue:** #50
- **Branch:** `m21-batalha`
- **PR:** aberto (`Closes #50`)
- **Status:** Esperando a aprovação do PO

## Resultado
- Tiros e poderes machucam as naves da outra equipe, nunca as da própria.
- A União da Terra ganha pontos derrubando invasores e pela cidade de pé.
- Naves do computador completam as duas equipes.
- Pontos das duas equipes no alto da tela; o placar diz quem venceu.
- Marcas em cima das naves mostram amigos e inimigos.
- Cada equipe nasce de um lado, com a câmera virada para a cidade.

## Testado
No Windows: StyLua, testes (Lune, 152/152) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Pelos dois lados, com o tiro normal: 105 acertos em naves, nenhum em nave da própria equipe.
- Laser do Guardião: 3 usos, 3 naves perseguidas e acertadas; nenhuma perdeu mais que metade da vida máxima, e nenhum prédio foi atingido.
- Três rodadas inteiras até o placar; "quem venceu" bateu com os pontos nas três. A cor e o texto do placar foram vistos na vitória da União da Terra.
- Trocar de equipe durante o placar e jogar a rodada seguinte do outro lado.
- Equilíbrio, com um jogador simulado de mira ruim: 905 × 679 e 1220 × 726 para os Invasores. Depois disso, o dano das naves do computador em prédios baixou de 0,7 para 0,5; com o valor final, uma rodada parcial de cerca de 2 minutos estava em 440 × 426 (com as naves tiradas do mapa em parte do tempo, para medir a velocidade).
- Quadros por segundo no mesmo lugar, alternando 4 vezes: média 48,5 sem as naves do computador e 46,7 com 7 delas. Na M20 a medida tinha sido 59–60; hoje, neste computador, nem sem as naves chegou a isso.
- Nenhum erro do jogo no Output.

## Não testado
- Mais de um jogador de verdade (dois jogadores se acertando, equipes grandes).
- Uma rodada inteira com os números finais.
- Bomba acertando nave, empate e vitória por cidade destruída: só as contas foram testadas (Lune).
- Celular, controle e jogo publicado.

## Pendências
- PO jogar e aprovar os números da batalha.
