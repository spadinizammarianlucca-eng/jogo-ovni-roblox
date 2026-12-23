# M04 — Invasão e pontos

- **Issue:** #5
- **Branch:** `m04-invasao`
- **PR:** #16
- **Status:** Concluída — PR #16 aprovado pelo PO e juntado em 2026-12-23

## Resultado
- Tiro normal segurando o botão esquerdo do mouse (`src/shared/Simulacao/Tiro.luau`, `src/server/Ovni/Tiros.luau`). A mira é o círculo no meio da tela (`src/server/Ovni/Mira.luau`).
- Prédios perdem vida, desabam e dão pontos a quem derruba (`src/server/Invasao/Alvos.luau`). O laser e a bomba agora também tiram vida.
- Rodada com começo, duração, fim, placar e recomeço (`src/server/Invasao/Rodada.luau`).
- Regras de dano, rodada e placar num módulo puro: `src/shared/Invasao/Regras.luau`.
- Relógio, pontos, mira e placar na tela (`src/shared/Interface/Rodada.client.luau`); tiros, barra de vida e desabamento (`src/shared/Efeitos/Invasao.client.luau`).
- Câmera mais alta (`src/shared/Interface/Camera.client.luau`), para o OVNI não tampar a mira.
- Números no GDD.

## Testado
No Windows, com StyLua 2.0.2, Lune 0.10.4 e Rojo 7.5.1:
- `stylua --check src/ tests/`: passou. `rojo build`: gerou o place.
- `lune run tests/rodar.luau`: **75/75 passaram** (7 casos novos da invasão).

No Roblox Studio (Windows), pelo Claude via MCP, com Play, 1 jogador, mouse e teclas simulados:
- Hunter: 4 tiros por segundo, que acertam onde está o círculo; um prédio grande caiu e deu 50 pontos.
- Laser: tirou 250 de vida de um prédio. Bomba: derrubou vários prédios de uma vez.
- Barra de vida, "+50", relógio e pontos aparecem na tela.
- Pontos iguais à soma dos prédios caídos (200 pontos, 7 prédios).
- Trapaça: o cliente mudou os próprios pontos; no servidor nada mudou. Ele só vê o número falso na própria tela.
- Numa cópia só de teste, com rodada de 45 s e placar de 8 s: a rodada acabou, o placar apareceu, os tiros durante o placar não valeram, a cidade voltou com 144 prédios, os pontos zeraram e o jogador voltou para o céu com a mesma classe.
- Na versão final, o relógio começa em 3:00.
- Nenhum erro dos scripts do projeto.

## Não testado / pendências
- Uma rodada inteira de 3 minutos do começo ao fim: só a versão curta.
- A rodada acabar antes porque a cidade inteira caiu: só nos testes do Lune.
- Vários jogadores: disputa pelo mesmo prédio e placar com mais de um nome.
- Controle (gamepad), celular e internet lenta. No celular ainda não há botões.
- Desempenho não medido com muitos desabamentos ao mesmo tempo.
