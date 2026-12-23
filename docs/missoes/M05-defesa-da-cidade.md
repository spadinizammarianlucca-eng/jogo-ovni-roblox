# M05 — Defesa da cidade

- **Issue:** #6
- **Branch:** `m05-defesa`
- **PR:** #17
- **Status:** Concluída — PR #17 aprovado pelo PO e juntado em 2026-12-23

## Resultado
- Torres antiaéreas que aparecem com o tempo, miram e atiram (`src/server/Defesa/Torres.luau`).
- Vida do OVNI: dano, recuperação, proteção ao nascer e explosão (`src/server/Ovni/Vida.luau`).
- Contas de mira, acerto, nível e recuperação num módulo puro: `src/shared/Defesa/Regras.luau`.
- As torres usam a mesma vida e os mesmos pontos dos prédios (`src/server/Invasao/Alvos.luau`), mas não contam para "a cidade inteira caiu".
- Tiros e explosões desenhados no cliente (`src/shared/Efeitos/Defesa.client.luau`); barra de vida e avisos em `src/shared/Interface/Vida.client.luau`.
- Números no GDD.

## Testado
No Windows, com StyLua 2.0.2, Lune 0.10.4 e Rojo 7.5.1:
- `stylua --check src/ tests/`: passou. `rojo build`: gerou o place.
- `lune run tests/rodar.luau`: **90/90 passaram** (9 casos da defesa e 6 arquivos novos que compilam).

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Rodada inteira de 3 minutos na versão final: mais torres em 1:00 e 2:00, placar aos 3:00 e rodada nova 15 segundos depois.
- Cada acerto tira 10. Parado, o Hunter explode; volta 5 segundos depois, com a vida cheia e protegido.
- Desviando de um lado para o outro, levou menos tiros do que parado.
- Uma torre caiu com tiros do Hunter (mouse simulado) e deu 40 pontos. Ela não voltou na mesma rodada.
- Reiniciar e trocar de classe não curaram.
- Longe das torres, a vida começou a voltar depois de 5 segundos, 10 por segundo.
- Scout invisível: nenhum tiro acertou durante os 5 segundos.
- No placar, com o OVNI parado perto das torres por 10 segundos: nenhum acerto.
- Rodada nova: 4 torres, 144 prédios e pontos em zero (numa cópia com rodada de 75 s).
- Barra de vida, "Protegido" e o aviso de explosão aparecem na tela.
- Nenhum erro dos scripts do projeto.

## Não testado / pendências
- Se a dificuldade está boa: só jogando. Quem fica parado perto do centro explode em cerca de 10 segundos, e antes disso no 3º minuto.
- O lugar onde o OVNI nasce fica dentro do alcance das torres; a proteção de 3 segundos é o que ajuda.
- Vários jogadores, controle (gamepad), celular e internet lenta.
- Desempenho não medido.
