# M20 — Duas equipes

- **Issue:** #48
- **Branch:** `m20-duas-equipes`
- **PR:** aberto (`Closes #48`)
- **Status:** Esperando a aprovação do PO

## Resultado
- Tela "Escolha o seu lado": Invasores ou União da Terra. Dá para trocar depois.
- 6 naves da União da Terra (`arte/terra.py`), com desenho nosso (D-004). O PO autorizou o envio das 18 malhas à conta dele.
- A União da Terra não estraga a cidade, e as torres não atiram nela.
- O servidor põe cada jogador no time do Roblox que corresponde à nave dele.

## Testado
No Windows: StyLua, testes (Lune, 135/135) e build (Rojo) passaram.

Malhas: as 18 peças têm até 16.524 triângulos (limite: 20 mil), e o tamanho no Roblox é igual ao do Blender.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- As telas de equipe e de nave mostram só as naves daquele lado; trocar de equipe no meio da partida funcionou nos dois sentidos.
- As 6 naves escolhidas pela tela: modelo, vida e equipe certos, e o poder de cada uma funcionou.
- Pela União da Terra: tiros do Guardião, laser e bombas (uma mirada de propósito em um prédio) não tiraram vida de nenhum prédio, e as torres não deram nenhum tiro.
- Pelos Invasores (Recruta): as torres atiraram e tiraram vida. Os tiros dele danificaram um prédio (conferido antes da troca dos modelos provisórios; o código é o mesmo).
- Quadros por segundo, parado, 10 s, duas vezes cada: Comandante 59 e 60; Recruta 60 e 59.
- Nenhum erro do jogo no Output.

## Não testado
- Mais de um jogador: as duas equipes ao mesmo tempo e a lista de jogadores com os dois lados.
- Celular, controle e jogo publicado.

## Pendências
- PO aprovar o PR e os números das 6 naves.
- A União da Terra ainda não ganha pontos: a batalha é a próxima missão.
