# M00 — Organização do projeto

- **Issue:** #1
- **Branch:** `m00-organizacao`
- **PR:** ver issue #1
- **Status:** Em revisão — aguarda aprovação do PO

## Resultado
- README.md e CLAUDE.md com papéis e regras.
- docs/ESTADO.md, GDD.md, BACKLOG.md, DECISOES.md e docs/missoes/ (M00–M06).
- Modelos: issue de missão, bug, decisão; modelo de PR.
- CI `.github/workflows/stylua.yml` + `stylua.toml`; `src/` criado com um módulo de exemplo para o CI ter o que verificar.
- GitHub: 13 labels, milestone MVP, issues #1–#7 (missões) e #8 (D-001, Rojo, proposta).
- Projeto antigo UFO INVASION não foi tocado.

## Testado
- `stylua --check src/` com StyLua 2.0.2 (Linux, no ambiente do Claude Code): **passou**.
- Controle negativo: arquivo mal formatado fora de `src/` → StyLua retornou erro (exit 1), confirmando que o check detecta problemas.
- Labels, milestone e issues: criados via API do GitHub e conferidos na resposta da API.
- O workflow do CI no GitHub Actions: resultado aparece no PR (não verificado antes da abertura).

## Não testado / pendências
- Nada depende do Roblox Studio nesta missão.
- D-001 (Rojo) aguarda aprovação do PO.
