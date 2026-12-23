# M03 — Classes de OVNI

- **Issue:** #4
- **Branch:** `m03-classes`
- **PR:** #15
- **Status:** Concluída — PR #15 aprovado pelo PO e juntado em 2026-12-23

## Resultado
- Classes num módulo de dados: `src/shared/Config/Classes.luau`. Regras e validação em `src/shared/Classes/Regras.luau` (puro).
- Tela de escolha ao entrar e botão "Trocar OVNI" (`src/shared/Interface/Escolha.client.luau`); o servidor confere a classe pedida.
- Poder na tecla Q (`src/shared/Simulacao/Poder.luau`), com recarga mostrada na tela. Segurar a tecla não repete.
- Laser e bomba: contas em `src/shared/Poderes/Trajetoria.luau` (puro); o servidor decide o que foi acertado (`src/server/Ovni/Poderes.luau`); o cliente só desenha (`src/shared/Efeitos`).
- Números no GDD.

## Testado
No Windows, com StyLua 2.0.2, Lune 0.10.4 e Rojo 7.5.1:
- `stylua --check src/ tests/`: passou. `rojo build`: gerou o place.
- `lune run tests/rodar.luau`: **57/57 passaram** (10 casos novos das classes e dos poderes).

No Roblox Studio (Windows), pelo Claude via MCP, com Play, 1 jogador, mouse e teclas simulados:
- Ninguém nasce antes de escolher; classes inválidas são ignoradas pelo servidor.
- Scout: 110 studs/s, vida 70, invisível por 5 s; Q durante a recarga não faz nada.
- Hunter: vida 100; o laser perseguiu e acertou um prédio.
- Destroyer: 55 studs/s, vida 180; a bomba acertou 2 prédios; segurar Q por 13 s usou o poder uma vez só.
- Reiniciar não zera a recarga.
- Trapaça: o cliente mudou a própria classe, a recarga e os usos; no servidor nada mudou.
- Nenhum erro dos scripts do projeto.

## Não testado / pendências
- Vários jogadores: não testado. Por isso, ninguém viu ainda o Scout sumir na tela de **outro** jogador.
- Controle (gamepad), celular e internet lenta: não testados. No celular ainda não há botão para o poder.
- O laser mira prédios. Perseguir jogadores ou defesas fica para quando existir combate (M04/M05).
- A invisibilidade é só visual: um cliente trapaceiro ainda pode descobrir onde o OVNI está.
