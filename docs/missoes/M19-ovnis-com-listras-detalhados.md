# M19 — OVNIs com listras mais detalhados

- **Issue:** #46
- **Branch:** `m19-ovnis-com-listras`
- **PR:** #47
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## Resultado
Os 15 OVNIs de 1, 3 e 5 listras ganharam o mesmo nível de detalhe dos 11 da M18 (`arte/detalhados1.py`). Desenho nosso (D-004). Cada um parte do modelo da M15, e as listras do capacete continuam à vista. Vida, dano, velocidade e poderes não mudaram.

As 45 malhas foram enviadas à conta do PO, com autorização dele em 2026-12-24. Cada uma tem até 17.808 triângulos (limite: 20 mil).

## Testado
No Windows: StyLua, testes (Lune, 129/129) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- As 45 malhas chegaram com o mesmo tamanho medido no Blender.
- Os 15 foram escolhidos pela tela e nasceram com o modelo, a vida e o poder certos.
- Poder usado: bomba (Nave-Mãe e Trovão), invisível (General) e laser (Colosso).
- Velocidade com a Nave-Mãe, a mais pesada: cerca de 60 quadros por segundo em voo e na tela de escolha, igual à versão da M18. 60 parece ser o teto neste computador, então uma diferença pequena não apareceria na medida.
- Nenhum erro do jogo no Output.
- A vida foi mantida cheia por um comando só do teste, para as torres não atrapalharem.

## Não testado
- Tiro normal com os modelos novos e o poder dos outros 11 (o código não mudou).
- Celular, controle, jogo publicado e mais de um jogador. Com vários OVNIs juntos na tela, o peso é maior.

## Pendências
- Nenhuma.
