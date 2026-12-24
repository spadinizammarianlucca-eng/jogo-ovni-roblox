# M17 — OVNIs exclusivos

- **Issue:** #42
- **Branch:** `m17-ovnis-exclusivos`
- **PR:** #43
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## Resultado
Quatro OVNIs novos, com desenho e nome nossos (`arte/exclusivos.py`). Cada um tem a sua cor de blindagem e de luz.
- **Eclipse:** o líder. Meia-lua dourada, sol negro atrás da cabeça, luz roxa.
- **Dragão:** a fera. Asas, cauda e pescoço comprido, vermelho com luz laranja.
- **Samurai:** o guerreiro. Armadura em camadas e duas espadas de luz azul.
- **Fantasma:** o espião. Asa voadora preta com luz verde.

Na tela de escolha há o grupo "Exclusivos", no alto, com uma estrela em cada cartão. Os números de vida, dano e poder ficam abaixo dos mais fortes de 5 listras.

As 12 malhas foram enviadas à conta do PO, com autorização dele em 2026-12-24. Cada uma tem até 14.188 triângulos (limite: 20 mil).

## Testado
No Windows: StyLua, testes (Lune, 129/129) e build (Rojo) passaram.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- As 12 malhas chegaram com o tamanho certo; os 30 modelos carregaram.
- Os quatro foram escolhidos pela tela e nasceram com a vida, a cor e o poder certos.
- Bomba do Dragão: feriu 2 prédios e deu pontos. Laser do Eclipse e do Samurai: dispararam, e os pontos subiram. Invisível do Fantasma: funcionou.
- Tiro normal com o Eclipse: saiu (não apontado para um prédio).
- A câmera da vitrine se afasta para os OVNIs grandes; os cartões de 3 e 5 listras continuam certos.
- Nenhum erro do jogo no Output.
- Depois desse teste mudou só o texto de descrição do Fantasma.

## Não testado
- Tiro normal do Dragão, do Samurai e do Fantasma (usam o mesmo código dos outros).
- Quadros por segundo com os exclusivos.
- Celular, controle, jogo publicado e mais de um jogador.

## Pendências
- Decidir como se consegue um exclusivo (Robux ou outro jeito). Por enquanto estão liberados para todos.
