# M01 — Cidade base

- **Issue:** #2
- **Branch:** `m01-cidade-base`
- **PR:** #11
- **Status:** Em revisão — rodou no Studio (teste do Claude); aguarda confirmação e aprovação do PO

## Resultado
- `default.project.json` do Rojo (D-001 aprovada).
- Cidade gerada por código (proposta D-002, #10):
  - `src/shared/Config/Cidade.luau`: todos os parâmetros (grade, tamanhos, alturas, tipos, spawns, teto).
  - `src/shared/Cidade/Layout.luau`: gerador puro e determinístico (sem APIs do Roblox) + validação da configuração.
  - `src/server/Cidade/Construtor.luau`: cria `Workspace.Cidade` (chão, calçadas, prédios, spawns), tags e atributos.
  - `src/server/Main.server.luau`: gera e constrói a cidade ao iniciar o servidor; remove o `Baseplate` padrão, se existir.
- Layout atual: 6×6 quarteirões, 144 prédios, 648×648 studs, **185 partes**. Detalhes no GDD.
- Prédios com tag `AlvoCidade` e atributos `Tipo`, `Vida`, `VidaMax`, `Pontos` (valores provisórios até a M04).
- 4 spawns do OVNI a 180 studs (tag `SpawnOVNI`); limites do mapa em atributos da pasta `Cidade`.
- Testes com Lune (`tests/`) e CI com StyLua, testes e build do Rojo.

## Testado
No ambiente do Claude Code (Linux), com StyLua 2.0.2, Lune 0.10.4 e Rojo 7.5.1:
- `lune run tests/rodar.luau`: **20/20 passaram**. Cobrem o layout (determinismo, quantidades, alturas, sem sobreposição, prédios dentro dos quarteirões e dos limites, centro mais alto, tipos/valores, spawns, orçamento de 500 partes, rejeição de config inválida, gerador aleatório) e a compilação de todo `src/`.
- Controles negativos: com prédios maiores que o lote, 2 testes falharam como esperado; com um arquivo de sintaxe quebrada em `src/`, o teste de compilação falhou como esperado.
- `stylua --check src/ tests/`: passou.
- CI no GitHub Actions (PR #11): StyLua, Testes (Lune) e Build (Rojo) passaram.
- `rojo build`: gerou o place; conferi com Lune que a árvore é `ReplicatedStorage.Shared` (Config/Cidade, Cidade/Layout, Versao) e `ServerScriptService.Server` (Main como Script, Cidade/Construtor como ModuleScript).

No Roblox Studio (Windows), pelo Claude via MCP, em 2026-12-23, com o `jogo-m01.rbxl` (scripts idênticos aos do commit `8aad737`) e Play com 1 jogador:
- Saída: `[Cidade] construída: 144 prédios, 185 partes, 648x648 studs`; nenhum erro dos scripts do projeto.
- 185 partes ancoradas; 144 prédios com tag e atributos; 4 spawns com tag; 36 calçadas; limites corretos.
- Alturas de 25 a 113 studs; tipos: 8 Pequeno, 105 Medio, 31 Grande.
- O personagem nasce no chão, anda na rua, sobe na calçada e é barrado pela parede do prédio.
- Cerca de 60 quadros por segundo numa medição de 5 s, só no PC do PO.

## Arquivo para testar
https://github.com/spadinizammarianlucca-eng/jogo-ovni-roblox/raw/testes/jogo-m01.rbxl

## Não testado / pendências
- Confirmação do PO no Studio.
- Celular e vários jogadores: não testados.
- Tipos (`--!strict`) não verificados por um analisador.
- A borda da cidade não tem parede: o personagem pode cair se andar até o fim (visto no mapa, queda não testada).
- Aprovação do layout e da D-002 pelo PO.
- O personagem padrão ainda nasce no chão (o OVNI vem na M02).
