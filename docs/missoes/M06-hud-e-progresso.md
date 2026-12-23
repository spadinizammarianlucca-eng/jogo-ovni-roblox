# M06 — HUD e progresso salvo

- **Issue:** #7
- **Branch:** `m06-progresso`
- **PR:** #18
- **Status:** Concluída — PR #18 aprovado pelo PO e juntado em 2026-12-23

## Resultado
- HUD: vida (M05), pontos e tempo (M04) e recarga do poder (M03) já estavam na tela. Entraram o recorde, os totais, o último OVNI e "Novo recorde!".
- `src/server/Progresso/Regras.luau`: contas do progresso (módulo puro).
- `src/server/Progresso/Cofre.luau`: carrega e salva um jogador, com novas tentativas. Não usa APIs do Roblox direto, então as falhas são testadas com Lune.
- `src/server/Progresso/init.luau`: liga o cofre aos jogadores, à rodada e ao fechamento do servidor.
- Tudo fica em uma chave por jogador, `User_{UserId}`.

### Como evita perder dados
- Cada salvamento é um pacote de ganhos somado ao que está gravado (`UpdateAsync`). Um servidor atrasado não apaga dados novos, então não foi preciso travar a sessão.
- Cada pacote tem um código. Se a gravação deu certo mas a resposta se perdeu, repetir não soma duas vezes.
- Dados de uma versão mais nova ou estragados não são alterados.

## Testado
No Windows, com StyLua 2.0.2, Lune 0.10.4 e Rojo 7.5.1:
- `stylua --check src/ tests/`: passou. `rojo build`: gerou o place.
- `lune run tests/rodar.luau`: **105/105 passaram** (11 casos do progresso: falha ao ler, falha ao salvar, resposta perdida, dois servidores, dados estragados).

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador, numa cópia com **cofre de mentira**, rodada de 25 s e pontos postos pelo teste:
- A tela de escolha mostra recorde, totais e "Último usado".
- Passar o recorde mostra "Novo recorde!" e salva.
- Com o cofre falhando, o jogo continuou e guardou os pontos; quando o cofre voltou, salvou tudo.
- Sair no meio da rodada salvou os pontos, sem contar a rodada.

No place final, sem publicar: aparece o aviso de que não abriu o progresso, e o jogo funciona.

Com o **DataStore de verdade**, no Studio, em um jogo novo publicado pelo PO (place 123435856571767, cofre `ProgressoTeste`), com pontos postos pelo teste:
- Uma rodada completa de 3 minutos com 120 pontos salvou; ao entrar de novo, recorde, totais e último OVNI voltaram.
- Parar o Play no meio da rodada seguinte, com 50 pontos, também salvou: total 170, recorde 120 e a rodada não contou.

## Não testado / pendências
- Jogo publicado aberto pelo aplicativo do Roblox (cofre `Progresso`), fora do Studio.
- Texto dos totais trocado depois dos testes, para não aparecer "1 rodadas": falta ver no Studio. O jogo publicado ainda tem o texto antigo.
- Vários jogadores, gamepad, celular e internet lenta.
- Cadastrar o modelo `User_{UserId}` no Creator Hub, para o Roblox apagar os dados de quem pedir.
