# M00 — Organização do projeto

- **Issue:** #1
- **Branch:** `m00-organizacao`
- **PR:** #9
- **Status:** Concluída — aprovada pelo PO e mergeada em 2026-12-23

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
- Workflow no GitHub Actions: job `stylua` passou no PR #9.

## Não testado / pendências
- Nada depende do Roblox Studio nesta missão.
- D-001 (Rojo) aprovada pelo PO depois do merge.
