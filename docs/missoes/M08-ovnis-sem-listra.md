# M08 — OVNIs novos: os 11 sem listra

- **Issue:** #21
- **Branch:** `m08-ovnis-sem-listra`
- **PR:** #22
- **Status:** Concluída — PR #22 aprovado pelo PO e juntado em 2026-12-24

## Resultado
- `arte/`: programas que montam os 11 OVNIs no Blender 4.4.3 e geram `Config/Modelos.luau`.
- `src/shared/Config/Classes.luau`: 11 classes no lugar do Scout, do Hunter e do Destroyer. Os poderes são os três que já existiam.
- `src/server/Ovni/Modelo.luau`: carrega os modelos do Roblox e veste o OVNI. Se algum falhar, fica o disco simples.
- `src/shared/Interface/Escolha.client.luau`: tela nova, com um cartão 3D para cada OVNI, detalhes ao lado e lista que rola (cabem os 26).
- `src/shared/Simulacao/Voo.luau`: o OVNI vira para onde a câmera olha. Antes ele ficava sempre virado para o mesmo lado do mapa, e o disco redondo escondia isso.
- Os modelos foram enviados à conta do PO pelo Importar 3D do Studio, com autorização dele. São 33 malhas.

## Testado
No Windows, com Lune 0.10.4 e Rojo 7.5.1:
- `lune run tests/rodar.luau`: **118/118 passaram**. `rojo build`: gerou o place.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Os 11 modelos carregam e, vestidos no OVNI, têm o tamanho e a posição do Blender. **Correção (M09):** o lado das peças não foi conferido e estava errado; ver #24.
- O OVNI fica virado para a câmera em todas as direções testadas (desvio de 0,0 grau).
- Escolher pelo cartão e pelo botão Jogar, voltar depois de explodir, e a explosão tirando o modelo inteiro da tela.
- Invisível, laser, tiro e bomba. Uma bomba do Cargueiro derrubou 3 prédios.
- Com malhas que não existem, o jogo continuou com o disco simples.
- Velocidade: 60,1 quadros por segundo girando a câmera por 8 s (pior quadro: 24 ms). Na M07, em outras vistas, foi de 55,8 a 59,9.
- Nenhum erro do projeto no console.

## Não testado / pendências
- O StyLua sumiu deste computador durante a missão; na versão final, quem confere é o CI.
- Jogo publicado, celular, computadores mais fracos e vários jogadores.
- Equilíbrio entre os 11 OVNIs: os números são uma proposta para o PO sentir jogando.
- A caixa de colisão é a mesma para todos; as pontas dos modelos maiores entram um pouco nas paredes.
- O jogo publicado continua na versão da M06.
