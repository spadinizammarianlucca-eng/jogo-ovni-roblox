# M16 — Cidade mais leve

- **Issue:** #40
- **Branch:** `m16-cidade-mais-leve`
- **PR:** #41
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## O que deixava lento
O limite é a placa de vídeo (a do computador do PO é integrada ao processador). Medimos tirando uma parte da cidade de cada vez:
- **O rio** era a peça que mais pesava sozinha: uma placa gigante que passava por baixo da cidade inteira.
- **Os enfeites dos prédios**, somados, também pesam, mas nenhum tipo pesa muito sozinho.
- Luzes, carros, brilho e o modo de iluminação quase não fizeram diferença.
- Durante as medições, o Firefox com vídeo usava cerca de um terço da placa de vídeo. Isso pode explicar por que o mesmo jogo dá 25 quadros por segundo num dia e 50 no outro; não foi testado com ele fechado.

## Resultado
- O rio e a margem de pedra agora ficam só em volta da cidade.
- As nuvens saíram: elas causavam a linha reta no horizonte e pesavam. O céu virou uma névoa de guerra, com as cores um pouco mais claras, sem sol nem lua.
- Os escombros só são montados quando o prédio cai (antes eram uns 2.600 blocos prontos à espera).
- A cidade é montada aos poucos, usando até 4 milésimos de segundo de cada quadro.

## Testado
No Windows: `stylua --check src/ tests/` passou; `lune run tests/rodar.luau`: **128/128 passaram** (dois testes novos, sobre o rio); `rojo build` gerou o place.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador. Chão, rio e nuvens da M15 foram refeitos na mesma partida e trocados com os novos 7 vezes em cada câmera (mediana):

| Câmera | M15 | M16 |
|---|---|---|
| Do alto, sobre a cidade | 41 quadros/s | 45 quadros/s |
| Abertura | 48 | 53 |
| Entre os prédios | 52 | 55 |

- A linha do horizonte sumiu nas direções olhadas, com a qualidade gráfica normal.
- Tiro do Recruta: um prédio (com a vida baixada pelo teste) caiu, deu 50 pontos e deixou escombros. Na rodada seguinte, os 144 prédios estavam de pé e sem escombros.
- Nenhum erro do jogo no Output.

## Não testado
- Celular, controle e computadores fracos.
- O jogo com o Firefox fechado.
- O jogo publicado e mais de um jogador.
- Se a montagem aos poucos deixa a entrada mais lisa: não foi medido.

## Pendências
- O ganho é pequeno (de 6% a 10%). Para ganhar mais, dá para trocar janelas e colunas por imagens na parede: são umas 3.300 peças a menos, mas é preciso enviar imagens à conta do PO.
- Nos primeiros segundos, o Roblox usa a qualidade gráfica mais baixa: aí ainda aparece a beirada do rio ao longe. O mesmo deve acontecer em aparelhos fracos.
