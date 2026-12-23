# M02 — Voo do OVNI

- **Issue:** #3
- **Branch:** `m02-voo`
- **Status:** Em revisão — aguarda o PO voar e aprovar

## Resultado
- O OVNI substitui o personagem (`src/server/Ovni/Modelo.luau`) e nasce num dos 4 pontos do céu, só depois de a cidade existir (`src/server/Ovni/Entrada.luau`).
- Voo com embalo. Números em `src/shared/Config/Voo.luau`; contas em `src/shared/Voo/Fisica.luau` (módulo puro).
- Controles de teclado e de controle; câmera padrão do Roblox no modo que acompanha o OVNI. Tabela no GDD.
- Limites do mapa, do teto e do chão.
- O servidor manda no movimento (D-003): `src/shared/Simulacao`.
- `default.project.json`: Server Authority ligado, nascimento automático desligado, scripts com `RunContext` (`emitLegacyScripts: false`).

## Testado
No Windows, com StyLua 2.0.2, Lune 0.10.4 e Rojo 7.5.1:
- `stylua --check src/ tests/`: passou. `rojo build`: gerou o place.
- `lune run tests/rodar.luau`: **37/37 passaram** (9 casos novos do voo).
- Controles negativos: sem limites, sem embalo e sem a proteção da entrada, os testes falharam como esperado.

No Roblox Studio (Windows), pelo Claude via MCP, com Play, 1 jogador e teclas simuladas:
- W, D, Espaço e Shift: o OVNI chega a 80 studs/s, desliza uns 40 studs ao soltar W e para; subir e descer a 45 studs/s.
- Parou no teto (292), no chão (5) e nas 4 bordas do mapa (316).
- Bateu num prédio a 80 studs/s: não atravessou nem virou.
- Trapaça: o cliente tentou se teleportar, ganhar velocidade e mudar a força por 2 s; no servidor nada mudou.
- Em cerca de 26 s de voo, nenhuma correção de previsão no cliente; pior quadro de 29 ms.
- Renasce quando o servidor zera a vida, e continua voando depois.

## Não testado / pendências
- Se o voo é gostoso e fácil de controlar: só o PO pode dizer.
- Botão de reiniciar do menu do Roblox: não testado. Zerar a vida só pelo cliente **não** faz renascer, então pode ser que esse botão não funcione.
- Controle (gamepad), vários jogadores e internet lenta: não testados.
- Celular: sem botões na tela ainda (só o plano, no GDD).
