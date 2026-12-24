# M11 — OVNIs de 5 listras

- **Issue:** #29
- **Branch:** `m11-ovnis-5-listras`
- **PR:** #30
- **Status:** Concluída — PR #30 aprovado pelo PO e juntado em 2026-12-24

## Resultado
- 3 OVNIs novos: General, Titã e Nave-Mãe. Desenho e nomes nossos, com rosto de robô e cinco listras acesas no capacete, inspirados no estilo escolhido pelo PO. Os 26 planejados estão prontos.
- `arte/grupo5.py`: os 3 modelos. 9 malhas enviadas à conta do PO pelo Importar 3D do Studio, com a autorização dada na M08.
- `src/shared/Config/Classes.luau`: as 3 classes, com os poderes que já existiam. A Nave-Mãe é a mais resistente e o Titã tem o laser mais forte. Por isso mudaram a descrição do Colosso (os números dele, não) e o teste.
- `src/shared/Interface/Escolha.client.luau`: a câmera da janelinha se afasta quando o modelo é alto. Os pés do Titã ficavam cortados.

## Testado
No Windows, com Lune 0.10.4 e Rojo 7.5.1:
- `lune run tests/rodar.luau`: **118/118 passaram**. `rojo build`: gerou o place.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Os 26 modelos carregam; o grupo "5 listras" aparece com 3 cartões. Escolher pelo cartão e pelo botão Jogar funcionou com o Titã.
- Os 3 novos: três partes cada, tamanho e posição iguais aos do Blender, vida certa.
- Laser do Titã (1 alvo), bomba da Nave-Mãe (8 alvos), invisibilidade do General (some e volta).
- Tiro normal: Titã 10 de 10 e General 10 de 10 num prédio. Explosão e volta com o General e o Titã.
- O Titã, o mais alto, não tampa a mira.
- Velocidade, com o mesmo OVNI no mesmo lugar: 35 e 35 quadros por segundo, contra 35 e 34 da M10 medida logo antes. Medida antes do ajuste da janelinha.
- Nenhum erro do projeto no console.

Nos testes de poder e de tiro, um comando de teste segurava a vida cheia e a posição do OVNI.

### Câmera presa (#25)
O console mostrou que a ferramenta de teste do Studio muda a câmera para `Scriptable` quando um comando dela está rodando na hora em que o OVNI nasce. Isso trava a câmera e deve ter causado o que vimos na M09. Em 3 partidas novas, escolhendo com clique e sem comando rodando na hora de nascer, a câmera acompanhou o OVNI depois da primeira explosão nas 3.

## Não testado / pendências
- StyLua local: quem confere é o CI.
- Tiro normal com a Nave-Mãe (usa o mesmo código).
- Jogo publicado, celular, computadores mais fracos e vários jogadores.
- Equilíbrio: os números são uma proposta. Os de 5 listras são os mais fortes, e todos podem ser escolhidos desde o começo.
- #25 continua aberta até o PO dizer se já viu a câmera presa jogando.
- O jogo publicado continua na versão da M06.
