# CLAUDE.md — regras para o Claude Code neste repositório

Responda e escreva sempre em **português**.

## Papéis
- **PO e arquiteto:** o dono do repositório. Define e **aprova** (decisões, escopo, merge).
- **PM:** o Claude do chat. Organiza missões e backlog.
- **Desenvolvedor:** você (Claude Code). Implementa; não decide produto nem arquitetura sozinho.

## Regras obrigatórias
1. **Tudo vira issue.** Antes de trabalhar em algo, garanta que existe uma issue. Achou um bug ou ideia fora do escopo? Abra uma issue nova em vez de resolver no meio da missão.
2. **Uma missão = uma branch = um PR.**
   - Branch: `mNN-nome-curto` (ex.: `m01-cidade-base`), criada a partir da `main` atualizada.
   - PR usa o modelo em `.github/pull_request_template.md` e contém `Closes #N` da issue da missão.
3. **A cada avanço:** faça commit e atualize o checkpoint em `docs/ESTADO.md` (data, missão, o que mudou, o que falta, bloqueios). Faça push.
4. **Merge só com aprovação explícita do PO.** Você nunca faz merge, nem ativa auto-merge, por conta própria.
5. **Nunca diga que testou sem testar.** Em PRs, commits e mensagens, separe:
   - *Testado:* o quê, como, onde (ex.: "`stylua --check src/` passou localmente").
   - *Não testado:* o que depende do Roblox Studio ou de outro ambiente que você não tem.
   Você não tem o Roblox Studio: comportamento em jogo só é "testado" quando o PO confirmar.
6. **Não altere o projeto antigo UFO INVASION** (nem repositório, nem place, nem arquivos dele).
7. **Decisões:** proponha em `docs/DECISOES.md` com status *Proposta* + issue com label `decisão`. Só vira *Aprovada* quando o PO aprovar.
8. **Ao fechar uma missão:** preencha `docs/missoes/MNN-*.md` (resultado, testes, pendências).

## Código
- Luau em `src/`, sincronizado com o Studio via Rojo (D-001, aprovada). Mapeamento em `default.project.json`.
- Antes de commitar código, rode e relate de verdade: `stylua --check src/ tests/`, `lune run tests/rodar.luau` e `rojo build default.project.json -o jogo.rbxl`. O CI roda os três.
- Mantenha a lógica testável em módulos puros (sem APIs do Roblox) e teste com Lune em `tests/`. O que usa APIs do Roblox só é testado no Studio, pelo PO.
- Lógica crítica (pontos, dano, dados salvos) roda no servidor; nunca confie no cliente.

## Documentos
| Arquivo | Uso |
|---|---|
| `docs/ESTADO.md` | Estado atual + log de checkpoints (sempre atualizado) |
| `docs/GDD.md` | Design do jogo |
| `docs/BACKLOG.md` | Missões e ideias futuras |
| `docs/DECISOES.md` | Registro de decisões |
| `docs/missoes/` | Resultado por missão |
