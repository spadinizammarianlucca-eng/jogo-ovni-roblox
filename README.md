# Jogo OVNI (Roblox)

Jogo Roblox novo em que o jogador é um **OVNI que invade a cidade**: voa, ataca prédios, ganha pontos e enfrenta as defesas da cidade.

> Este repositório é um projeto **novo**. O projeto antigo **UFO INVASION** não faz parte dele e **não deve ser alterado**.

## Classes (propostas)
| Classe | Perfil | Habilidade |
|---|---|---|
| Scout | Rápido | Invisibilidade |
| Hunter | Equilibrado | Laser que persegue o alvo |
| Destroyer | Lento | Bomba de plasma |

Mais classes virão depois do MVP. Detalhes em [docs/GDD.md](docs/GDD.md).

## Papéis
| Quem | Papel | Responsabilidade |
|---|---|---|
| Você (dono do repositório) | **PO e arquiteto** | Define o produto e a arquitetura; **aprova** decisões e merges |
| Claude do chat | **PM** | Organiza missões, prioridades e backlog com o PO |
| Claude Code | **Desenvolvedor** | Implementa as missões, abre PRs e mantém o estado atualizado |

## Regras de trabalho
1. **Tudo vira issue.** Missão, tarefa, bug, decisão ou ideia: sem issue, não existe.
2. **Uma missão = uma branch = um PR.** Branch `mNN-nome-curto` (ex.: `m02-voo`); o PR fecha a issue da missão.
3. **A cada avanço:** commit + checkpoint em [docs/ESTADO.md](docs/ESTADO.md).
4. **Merge só com aprovação do PO.** Ninguém faz merge sem o "aprovado" explícito do PO.
5. **Nunca dizer que testou sem testar.** Todo relato separa o que foi testado (como e onde) do que não foi.
6. **O projeto antigo UFO INVASION não é alterado.**

## Missões do MVP
| Missão | Tema | Issue |
|---|---|---|
| M00 | Organização do projeto | #1 |
| M01 | Cidade base | #2 |
| M02 | Voo do OVNI | #3 |
| M03 | Classes de OVNI | #4 |
| M04 | Invasão e pontos | #5 |
| M05 | Defesa da cidade | #6 |
| M06 | HUD e progresso salvo | #7 |

Resultado de cada missão em [docs/missoes/](docs/missoes/).

## Estrutura
```
src/                 código Luau do jogo (sincronizado via Rojo)
tests/               testes com Lune (fora do Studio)
default.project.json projeto do Rojo
docs/ESTADO.md       estado atual e checkpoints
docs/GDD.md          documento de design do jogo
docs/BACKLOG.md      missões e ideias futuras
docs/DECISOES.md     registro de decisões (propostas e aprovadas)
docs/missoes/        resultado de cada missão
.github/             modelos de issue/PR e CI (StyLua, Lune, Rojo)
```

## Código e ferramentas
- Código em `src/`, sincronizado com o Roblox Studio via **Rojo** (D-001, aprovada).
  - `src/shared` → `ReplicatedStorage.Shared`
  - `src/server` → `ServerScriptService.Server`
- Ferramentas e versões usadas no CI: StyLua 2.0.2, Lune 0.10.4, Rojo 7.5.1.
- O CI roda em todo PR: `stylua --check src/ tests/`, `lune run tests/rodar.luau` e `rojo build`.

## Como rodar no Studio
1. Instale o Rojo 7.5.1 e o plugin do Rojo no Studio.
2. Na raiz do repositório: `rojo serve` (ou `rojo build default.project.json -o jogo.rbxl` e abra `jogo.rbxl`).
3. No Studio, conecte o plugin do Rojo e aperte **Play**. A cidade é gerada ao iniciar o servidor; o Output mostra `[Cidade] construída: ...`.

## Testes fora do Studio
```
lune run tests/rodar.luau
```
Testa a lógica dos módulos puros (sem APIs do Roblox) e se todo `src/` compila. Comportamento dentro do jogo só é confirmado no Studio.
