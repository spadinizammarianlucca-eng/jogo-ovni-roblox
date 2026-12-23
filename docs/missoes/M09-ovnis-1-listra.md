# M09 — OVNIs de 1 listra

- **Issue:** #23 (e o defeito #24)
- **Branch:** `m09-ovnis-1-listra`
- **PR:** #26
- **Status:** Concluída — PR #26 aprovado pelo PO e juntado em 2026-12-24

## Resultado
- 6 OVNIs novos: Falcão, Caçador, Garra, Bombardeiro, Vulcão e Aríete. Desenho e nomes nossos, com rosto de robô, inspirados no estilo escolhido pelo PO.
- `arte/pecas.py`: o capacete aceita listras acesas. `arte/grupo1.py`: os 6 modelos.
- `src/shared/Config/Classes.luau`: as 6 classes, com os três poderes que já existiam.
- 18 malhas enviadas à conta do PO pelo Importar 3D do Studio, com a autorização dada na M08.
- **Correção (#24):** o importador do Studio vira cada malha 180 graus. As peças da M08 também estavam assim. `src/server/Ovni/Modelo.luau` agora desfaz esse giro em todos os 17.

## Testado
No Windows, com Lune 0.10.4 e Rojo 7.5.1:
- `lune run tests/rodar.luau`: **118/118 passaram**. `rojo build`: gerou o place.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- As 51 malhas dos 17 OVNIs estão do mesmo lado que no Blender (maior diferença: 0,02 stud).
- Os 6 novos: tamanho, posição, vida certa e virados para a câmera (0,0 grau).
- Tela de escolha: o grupo "1 listra" aparece com 6 cartões; escolher pelo cartão e pelo botão Jogar funcionou com o Vulcão.
- Laser do Vulcão (acertou 1 alvo), bomba do Bombardeiro (5 alvos, 50 pontos), invisibilidade do Caçador (some e volta), explosão e volta.
- Velocidade, com o mesmo OVNI no mesmo lugar: 34 e 37 quadros por segundo, contra 35 e 35 da M08 medida logo antes. O computador estava mais lento que no dia da M08 (60).
- Nenhum erro do projeto no console.

## Não testado / pendências
- StyLua local: quem confere é o CI.
- Poderes do Falcão, da Garra e do Aríete (usam o mesmo código dos testados) e o tiro normal com os 6 novos.
- Jogo publicado, celular, computadores mais fracos e vários jogadores.
- Equilíbrio: os números são uma proposta para o PO sentir jogando.
- Defeito antigo, já na M08: na primeira explosão da partida, a câmera pode ficar presa no lugar antigo (#25).
- O jogo publicado continua na versão da M06.
