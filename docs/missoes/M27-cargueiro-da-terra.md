# M27 — Cargueiro da União da Terra

- **Issue:** #62
- **Branch:** `m27-cargueiro-da-terra`
- **PR:** ainda não
- **Status:** Em andamento; falta enviar o modelo ao Roblox

## Resultado
- Nave nova: o Transportador (`arte/cargueiro_terra.py`, desenho nosso), com quatro hélices, dois hangares e três canhões.
- Os cargueiros das duas equipes chegam juntos, a cada 55 segundos, um de cada lado da cidade.
- O da Terra tem 3 lasers que só atacam invasores e solta 10 navezinhas. Ele nunca estraga a cidade.
- Cada cargueiro tem a sua placa: NOSSO CARGUEIRO ou CARGUEIRO INIMIGO.
- `sobraDepois` passou de 15 para 5 segundos: no teste, a terceira vinda se perdeu por 1 segundo.

## Testado
StyLua e Rojo passaram no Windows. Lune: 189 de 190; o que falha é "falta o modelo Transportador", até o envio.

No Roblox Studio (Windows), pelo Claude via MCP, numa cópia com o modelo do Encouraçado no lugar do Transportador e `sobraDepois` ainda em 15, com 1 jogador parado na Terra, 1 rodada:
- Os dois chegaram juntos aos 20 e aos 102 segundos (depois das naves-mãe), com lasers, portões e navezinhas dos dois lados.
- Entre 36 e 57 quadros por segundo.
- Placar final: invasores 1140, Terra 689.
- Nenhum erro do jogo no Output.

## Não testado
- O modelo novo dentro do jogo.
- Mais de um jogador de verdade, celular, controle e jogo publicado.

## Pendências
- PO permitir o envio das 3 malhas.
