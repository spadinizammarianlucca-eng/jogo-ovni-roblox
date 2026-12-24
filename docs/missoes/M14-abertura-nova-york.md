# M14 — Abertura de Nova York

- **Issue:** #36
- **Branch:** `m14-abertura-nova-york`
- **PR:** #38
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## Resultado
Agora dá para ver logo que o jogo se passa em Nova York.
- Ao entrar, a câmera dá a volta na cidade em guerra, com o nome **NOVA YORK**, a missão e o botão **Começar**.
- Depois vem a escolha do OVNI, com a cidade aparecendo mais atrás dela.
- O nome da cidade aparece de novo, por pouco tempo, quando o primeiro OVNI nasce.

Nome e textos ficam em `src/shared/Config/Cenario.luau`, para trocar quando vierem outros cenários. A tela está em `src/shared/Interface/Abertura.luau`.

## Testado
No Windows: StyLua, testes (Lune) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador, **já com os OVNIs da M15 juntos**:
- Abertura, botão Começar, escolha e botão Jogar funcionaram em sequência.
- O nome apareceu ao nascer e sumiu sozinho.
- A câmera passou a seguir o OVNI e continuou certa depois de uma explosão.
- Nenhum erro do jogo no Output.

## Não testado
- Esta branch sozinha, sem os OVNIs da M15.
- Celular, controle e telas pequenas.
- O jogo publicado e mais de um jogador.

## Pendências
- Ao longe aparece uma linha reta entre o chão e o céu. Já existia na M12; fica para a missão da velocidade da cidade.
