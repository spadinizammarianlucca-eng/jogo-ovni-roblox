# M20 — Duas equipes

- **Issue:** #48
- **Branch:** `m20-duas-equipes`
- **PR:** ainda não aberto
- **Status:** Em andamento (esperando o PO ver as imagens)

## Resultado até agora
- Tela "Escolha o seu lado": Invasores ou União da Terra. Dá para trocar depois.
- 6 naves da União da Terra desenhadas (`arte/terra.py`), com desenho nosso (D-004).
- A União da Terra não estraga a cidade, e as torres não atiram nela.
- No jogo, as 6 ainda usam **modelos provisórios** (OVNIs que já existem), marcados em `Modelos.luau`.

## Testado
No Windows: StyLua, testes (Lune, 135/135) e build (Rojo) passaram.

No Blender: as 18 peças têm até 16.524 triângulos (limite: 20 mil) e cabem no limite de 10 studs para cada lado.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador, com os modelos provisórios:
- As telas de equipe e de nave aparecem e mostram só as naves daquele lado; trocar de equipe no meio da partida funcionou.
- Guardião, parado perto das torres por cerca de 20 segundos: 22 tiros e 1 laser na cidade, nenhum prédio perdeu vida e nenhuma torre atirou.
- Recruta, no mesmo lugar: prédio perdeu vida, as torres deram 7 tiros e a vida caiu de 100 para 40.
- Nenhum erro do jogo no Output.

## Não testado
- As 6 naves com os modelos de verdade, e as outras 5 em voo.
- Bomba e invisível da União da Terra; lista de jogadores com as duas equipes ao mesmo tempo.
- Quadros por segundo, celular, controle, jogo publicado e mais de um jogador.

## Pendências
- PO aprovar as naves e os números e autorizar o envio das 18 malhas à conta dele.
