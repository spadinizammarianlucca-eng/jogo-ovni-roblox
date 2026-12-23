# M01 — Cidade base

- **Issue:** #2
- **Branch:** `m01-cidade-base`
- **PR:** #11
- **Status:** Em revisão — aguarda teste no Studio e aprovação do PO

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

## Arquivo para testar
https://github.com/spadinizammarianlucca-eng/jogo-ovni-roblox/raw/testes/jogo-m01.rbxl

## Não testado / pendências
- **Nada foi executado dentro do Roblox.** `Construtor.luau` e `Main.server.luau` só foram compilados; não foram executados nem checados por tipos (`--!strict` não foi verificado por um analisador). O PO precisa dar Play no Studio e confirmar:
  - o Output mostra `[Cidade] construída: 144 prédios, 185 partes, 648x648 studs`;
  - a cidade aparece e o personagem não cai no vazio;
  - desempenho aceitável.
- Aprovação do layout e da D-002 pelo PO.
- O personagem padrão ainda nasce no chão (o OVNI vem na M02).
