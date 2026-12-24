# M12 — Nova York em guerra

- **Issue:** #31
- **Branch:** `m12-nova-york`
- **PR:** #33
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## Resultado
Primeiro cenário real pedido pelo PO. Tudo é criação nossa; as marcas dos painéis são inventadas.
- **Prédios** mais altos (20 a 170 studs), de tijolo, pedra ou vidro, com escadas de incêndio, caixas d'água e topos em degraus. Parte está quebrada ou em chamas.
- **Ruas** com táxis, carros destruídos, crateras, entulho e painéis.
- **Em volta:** rio, píeres, ponte quebrada, prédios na outra margem e quatro naves invasoras no céu.
- **Clima:** céu nublado, fumaça e luz avermelhada.
- **Queda:** os enfeites afundam com o prédio e ficam escombros até a rodada seguinte.
- O OVNI começa mais alto (230) e o teto do voo subiu para 350. Vida, pontos e quantidade de cada tipo de prédio não mudaram (8 pequenos, 105 médios, 31 grandes).

## Testado
No Windows: `stylua --check src/ tests/` passou; `lune run tests/rodar.luau`: **122/122 passaram**; `rojo build` gerou o place.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Escolher o OVNI, nascer no céu e ver a cidade.
- Tiro normal: o prédio de 250 de vida caiu e deu 25 pontos.
- Bomba de plasma da Nave-Mãe: 10 prédios caíram, com a vida deles baixada antes pelo teste. Os 10 deixaram escombros; na rodada seguinte os 144 prédios estavam de pé e sem escombros. Feito numa versão anterior, com o mesmo código de queda.
- Nenhum erro do jogo no Output.
- **Velocidade:** 25 a 32 quadros por segundo nesta missão, contra 32 a 35 na M11, no mesmo computador e na janela do Studio. Ficou mais pesado. Desligar fumaça, nuvens, reflexos, sombras ou materiais, um de cada vez, quase não mudou nada.

## Não testado
- Celular, controle e computadores fracos.
- O jogo publicado e mais de um jogador.
- Os outros poderes na cidade nova.

## Pendências
- A velocidade merece atenção antes de as equipes entrarem.
- D-004 (#32): aprovada pelo PO em 2026-12-24.
