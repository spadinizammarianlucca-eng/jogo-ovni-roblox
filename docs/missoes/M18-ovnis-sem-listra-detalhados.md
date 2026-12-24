# M18 — OVNIs sem listra mais detalhados

- **Issue:** #44
- **Branch:** `m18-ovnis-mais-detalhados`
- **PR:** #45
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## Resultado
O PO queria os OVNIs iguais às fotos da wiki. Sem a licença, vale a D-004: mesmo clima, com desenho e nome nossos. Em 2026-12-24 ele pediu "o mais parecido possível", sem ser igual.

Os 11 OVNIs sem listra ganharam armas, lâminas, mísseis, cabos, torretas e enfeites de capacete (`arte/detalhados0.py`). Cada um parte do modelo da M15. Vida, dano, velocidade e poderes não mudaram.

As 33 malhas foram enviadas à conta do PO, com autorização dele em 2026-12-24. Cada uma tem até 17.730 triângulos (limite: 20 mil).

## Testado
No Windows: StyLua, testes (Lune, 129/129) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- As 33 malhas chegaram com o mesmo tamanho medido no Blender.
- Os 11 foram escolhidos pela tela e nasceram com o modelo, a vida e o poder certos.
- Poder usado: invisível (Vigia), bomba (Foguete, que deu 75 pontos) e laser (Artilheiro e Canhão).
- Velocidade, no mesmo lugar e com a Recruta: 29,2 quadros por segundo, contra 29,4 na M17. Na tela de escolha: 27,6 contra 28,6. A diferença é menor que a variação entre as medidas.
- Nenhum erro do jogo no Output.
- Depois do Vigia, a vida foi mantida cheia por um comando só do teste, para as torres não atrapalharem.

## Não testado
- Tiro normal com os modelos novos e o poder dos outros 7 (o código não mudou).
- Celular, controle, jogo publicado e mais de um jogador.

## Pendências
- Os 15 OVNIs com listras no mesmo nível, se o PO gostar destes.
