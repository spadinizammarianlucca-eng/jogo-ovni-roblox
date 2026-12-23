# CLAUDE.md — regras para o Claude Code neste repositório

Responda e escreva sempre em **português**.

## Quem é o PO: leia antes de responder
O PO tem **12 anos**. Tudo o que for para ele tem que ser **simples, direto e concreto**.

**Toda vez que você terminar um trabalho**, termine a resposta com a seção **"O que você precisa fazer agora"**:
- Passos **numerados**, um por linha, frases curtas.
- **Links clicáveis** para tudo (arquivo para baixar, PR, issue).
- Diga **onde fica cada botão** (nome da aba e do botão, em português e em inglês) e a **tecla** de atalho.
- Diga **o que ele deve ver** quando der certo e **o que fazer** se der errado.
- Diga exatamente **o que responder** (ex.: "responda 'aprovado'").
- Se não precisa fazer nada, diga isso: "Você não precisa fazer nada agora."

Regras para as instruções:
- **Nada de terminal ou comandos** para o PO (nada de `rojo serve`, `git`, etc.).
- Teste no Studio: gere o arquivo do jogo (`rojo build ... -o jogo-mNN.rbxl`), faça commit dele na branch **`testes`** (só arquivos de teste, sem código; atualize o `LEIA-ME.md` dela) e mande o **link direto**: `https://github.com/spadinizammarianlucca-eng/jogo-ovni-roblox/raw/testes/jogo-mNN.rbxl`. (Esta sessão não pode criar releases no GitHub.) Siga o roteiro de [docs/COMO-TESTAR.md](docs/COMO-TESTAR.md) e mande o link desse guia.
- Evite palavras técnicas; se precisar usar uma, explique em poucas palavras.
- Coloque as mesmas instruções na seção "O que você precisa fazer" do PR.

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
- Luau em `src/` (proposta D-001: sincronizado com o Studio via Rojo).
- Formatação: StyLua com `stylua.toml`. Rode `stylua --check src/` antes de commitar código; o CI bloqueia o PR se falhar.
- Lógica crítica (pontos, dano, dados salvos) roda no servidor; nunca confie no cliente.

## Documentos
| Arquivo | Uso |
|---|---|
| `docs/ESTADO.md` | Estado atual + log de checkpoints (sempre atualizado) |
| `docs/GDD.md` | Design do jogo |
| `docs/BACKLOG.md` | Missões e ideias futuras |
| `docs/DECISOES.md` | Registro de decisões |
| `docs/missoes/` | Resultado por missão |
