# M13 — Naves mais realistas

- **Issue:** #34 (fecha também a #25)
- **Branch:** `m13-naves-realistas`
- **PR:** #35
- **Status:** Concluída (aprovada pelo PO em 2026-12-24)

## Resultado
Os 26 OVNIs ficaram com cara de nave de guerra. O desenho continua sendo nosso.
- **Metal gasto:** blindagem pintada com placas, rebites, tinta lascada, arranhões, ferrugem e fuligem; nas outras peças, aço riscado e amassado. Vale no jogo e na tela de escolha.
- **Luz:** cada OVNI ilumina em volta com a cor da classe e tem um jato embaixo.
- **Estragos:** com menos de metade da vida, solta fumaça e faíscas e a luz falha. Invisível, nada disso aparece.
- Vida, dano, velocidade e formato não mudaram.

Como foi feito:
- `arte/texturas.py` desenha as 8 imagens (cor, relevo, aspereza e metal de cada material).
- As imagens foram enviadas à conta do PO, com autorização dele em 2026-12-24. Os números delas estão nos materiais `Casco` e `Aco`, no `default.project.json`.
- `src/shared/Efeitos/Ovni.client.luau` faz luz, jato, fumaça e faíscas na tela de cada jogador. Ajustes em `src/shared/Config/Visual.luau`.

## Testado
No Windows: `stylua --check src/ tests/` passou; `lune run tests/rodar.luau`: **124/124 passaram**; `rojo build` gerou o place.

No Roblox Studio (Windows), pelo Claude via MCP, com Play e 1 jogador:
- Os 26 modelos carregaram com o metal gasto. De perto foram vistos 7: Recruta, Vigia, Aranha, Nave-Mãe, Colosso, Fortaleza e Titã.
- Tela de escolha com o metal gasto (só o grupo sem listra ficou à vista).
- Com pouca vida (baixada pelo teste), fumaça e faíscas apareceram.
- Vigia invisível: luz, jato, fumaça e faíscas sumiram, e voltaram depois.
- Explosão: os efeitos sumiram e voltaram com o OVNI novo. A câmera voltou junto, em 2 testes (#25).
- Nenhum erro do jogo no Output.
- **Velocidade**, com a mesma câmera parada e 3 medições de 5 segundos: M12 56,5 / 56,7 / 49,3 quadros por segundo; M13 56,7 / 55,2 / 50,1. Não ficou mais pesado. Os números não se comparam com os da M12, medidos de outro jeito.

## Não testado
- Celular, controle e computadores fracos.
- O jogo publicado e mais de um jogador (vários OVNIs com luz e fumaça ao mesmo tempo).
- As texturas em gráficos baixos.

## Pendências
- O PO achou os OVNIs ainda feios e pouco realistas: o formato será refeito na M15 (#37).
- O PO não percebeu que a cidade era Nova York: M14 (#36).
- Melhorar a velocidade da cidade antes de as equipes entrarem.
