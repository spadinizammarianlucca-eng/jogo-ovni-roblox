# M07 — Cidade mais bonita

- **Issue:** #19
- **Branch:** `m07-cidade-bonita`
- **PR:** #20
- **Status:** Concluída — PR #20 aprovado pelo PO e juntado em 2026-12-23

## Resultado
- `src/shared/Config/Visual.luau`: cores, estilos e quantidades.
- `src/shared/Cidade/Decoracao.luau`: calcula os enfeites a partir do layout (módulo puro).
- `src/shared/Efeitos/Cidade.client.luau`: desenha os enfeites só na tela do jogador, sem colisão, e mostra ou esconde conforme o prédio está de pé.
- `src/server/Cidade/Construtor.luau`: a parede usa o material e a cor do estilo.
- `default.project.json`: luz, céu e neblina de começo da noite.
- Lugar, tamanho, vida e pontos dos prédios e as torres não mudaram.

## Testado
No Windows, com StyLua 2.0.2, Lune 0.10.4 e Rojo 7.5.1:
- `stylua --check src/ tests/`: passou. `rojo build`: gerou o place.
- `lune run tests/rodar.luau`: **115/115 passaram** (6.741 peças de enfeite e 72 luzes).

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador, numa cópia igual com rodada de 40 s:
- Visual conferido em fotos do alto, da rua e jogando.
- O tiro atravessa os enfeites e acerta o prédio. Um prédio de 250 de vida caiu e deu 25 pontos.
- Os enfeites dele sumiram com ele e voltaram na rodada seguinte; os dos outros prédios ficaram.
- Nenhum erro do projeto no console.

Velocidade no mesmo PC, com a janela visível e 6 s por vista (qualidade gráfica automática, então o Roblox pode baixar detalhes sozinho):

| Vista | M06 | M07 |
|---|---|---|
| Do alto | 60,0 quadros/s | 59,3 quadros/s |
| No meio | 60,0 quadros/s | 55,8 quadros/s |
| Na rua | 60,0 quadros/s | 59,9 quadros/s |

## Não testado / pendências
- Celular e computadores mais fracos: a cidade ficou mais pesada para desenhar (até 83 mil triângulos; antes, 5 mil).
- Vários jogadores.
- Na qualidade automática, o Roblox pode apagar o clarão dos postes no chão; aconteceu em uma das fotos.
- Na animação da queda aparece o bloco do prédio sem janelas.
- O jogo publicado continua na versão da M06.
