# M10 — OVNIs de 3 listras

- **Issue:** #27
- **Branch:** `m10-ovnis-3-listras`
- **PR:** #28
- **Status:** Concluída — PR #28 aprovado pelo PO e juntado em 2026-12-24

## Resultado
- 6 OVNIs novos: Centurião, Polvo, Trovão, Escorpião, Fortaleza e Colosso. Desenho e nomes nossos, com rosto de robô e três listras acesas no capacete, inspirados no estilo escolhido pelo PO.
- `arte/grupo3.py`: os 6 modelos. 18 malhas enviadas à conta do PO pelo Importar 3D do Studio, com a autorização dada na M08.
- `src/shared/Config/Classes.luau`: as 6 classes, com os três poderes que já existiam. São mais fortes que as dos grupos anteriores.
- O Colosso passou a ser o mais resistente e o de laser mais forte. Por isso mudaram as descrições do Canhão e do Cargueiro (os números deles, não) e o teste que dizia que o Cargueiro era o mais resistente.

## Testado
No Windows, com Lune 0.10.4 e Rojo 7.5.1:
- `lune run tests/rodar.luau`: **118/118 passaram**. `rojo build`: gerou o place.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Os 23 modelos carregam; o grupo "3 listras" aparece com 6 cartões. Escolher pelo cartão e pelo botão Jogar funcionou com o Colosso.
- Os 6 novos: três partes cada, tamanho e posição iguais aos do Blender, vida certa.
- Poderes dos 6: laser do Centurião, do Escorpião e do Colosso (1 alvo cada), bomba do Trovão (4 alvos) e da Fortaleza (7 alvos), invisibilidade do Polvo (some e volta).
- Tiro normal com o Centurião: 18 tiros, 18 acertos num prédio. Explosão e volta com o Colosso.
- Velocidade, com o mesmo OVNI no mesmo lugar: 35 e 35 quadros por segundo, contra 35 e 36 da M09 medida logo depois.
- Nenhum erro do projeto no console.

Nos testes de poder e de tiro, um comando de teste segurava a vida cheia e a posição do OVNI.

## Não testado / pendências
- StyLua local: quem confere é o CI.
- Tiro normal com os outros cinco (usa o mesmo código).
- Jogo publicado, celular, computadores mais fracos e vários jogadores.
- Equilíbrio: os números são uma proposta para o PO sentir jogando. Os de 3 listras são bem mais fortes, e todos podem ser escolhidos desde o começo.
- Ao entrar, as figuras dos cartões podem levar alguns segundos para aparecer.
- Câmera presa na primeira explosão (#25) continua aberta.
- O jogo publicado continua na versão da M06.
