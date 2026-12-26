# M27 — Cargueiro da União da Terra

- **Issue:** #62
- **Branch:** `m27-cargueiro-da-terra`
- **PR:** #63 (`Closes #62`)
- **Status:** Pronta, aguardando a aprovação do PO

## Resultado
- Nave nova: o Transportador (`arte/cargueiro_terra.py`, desenho nosso), com quatro hélices, dois hangares e três canhões. As 3 malhas foram enviadas à conta do PO, com a permissão dele.
- Os cargueiros das duas equipes chegam juntos, a cada 55 segundos, um de cada lado da cidade.
- O da Terra tem 3 lasers que só atacam invasores e solta 10 navezinhas. Ele nunca estraga a cidade.
- Cada cargueiro tem a sua placa: NOSSO CARGUEIRO ou CARGUEIRO INIMIGO.

Ajustes para os cargueiros virem mesmo 3 vezes e o jogo não pesar:
- `sobraDepois` passou de 15 para 5 segundos: num teste, a terceira vinda se perdeu por 1 segundo.
- As naves-mãe esperam 21 segundos em vez de 20: antes podiam passar na frente do primeiro cargueiro.
- As navezinhas que sobraram somem quando os próximos cargueiros chegam: antes juntavam mais de 50 naves no fim da rodada.

## Testado
StyLua, Lune (190 de 190) e Rojo passaram no Windows.

No Roblox Studio (Windows), pelo Claude via MCP, com 1 jogador parado:
- **Versão final, na Terra, 1 rodada inteira:** os dois cargueiros chegaram aos 20, 94 e 130 segundos, e as naves-mãe lutaram dos 52 aos 94. Nunca mais de 27 naves do computador nas trocas de fase medidas. Placar: invasores 1425, Terra 935.
- **Antes dos dois últimos ajustes, nos invasores, 1 rodada:** o modelo novo, os três lasers saindo dos canhões, os portões abrindo, as navezinhas e as placas conferidos por foto. Placar: Terra 1675, invasores 635.
- Nenhum erro do jogo no Output.

Velocidade: entre 22 e 28 quadros por segundo na versão final, igual antes e durante os cargueiros. Numa rodada anterior, com o modelo do Encouraçado no lugar do novo, foram entre 36 e 57.

## Não testado
- Equilíbrio com jogadores ativos: nas 3 rodadas perdeu a equipe do jogador parado.
- Velocidade do modelo novo com o computador livre.
- Mais de um jogador de verdade, celular, controle e jogo publicado.

## Pendências
- PO jogar e aprovar.
