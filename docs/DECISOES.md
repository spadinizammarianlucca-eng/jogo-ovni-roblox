# Registro de decisões

Status possíveis: **Proposta** (aguarda PO) · **Aprovada** · **Rejeitada** · **Substituída**.
Só o PO muda uma decisão para Aprovada/Rejeitada.

---

## D-001 — Código em `src/` sincronizado com o Studio via Rojo
- **Status:** Aprovada (PO, 2026-12-23)
- **Data:** 2026-12-23
- **Issue:** #8
- **Contexto:** o desenvolvedor (Claude Code) trabalha com arquivos e Git, sem acesso ao Roblox Studio. É preciso que o código seja revisável em PR e verificável em CI.
- **Proposta:** todo o código Luau fica em `src/` no repositório e é sincronizado com o Studio usando Rojo (`default.project.json`, criado na M01). Formatação com StyLua, verificada no CI.
- **Consequências:** o PO precisa instalar Rojo e o plugin do Studio. Mapa e modelos grandes podem ficar no place do Studio; definir na M01.
- **Alternativas:** editar scripts direto no Studio (sem revisão em PR nem CI).

---

## D-002 — Cidade base gerada por código a partir de configuração
- **Status:** Aprovada (PO, 2026-12-23)
- **Data:** 2026-12-23
- **Issue:** #10
- **Contexto:** a M01 precisa de uma cidade. Construí-la à mão no Studio deixaria o mapa fora do Git e sem revisão em PR (contra o espírito da D-001), e o desenvolvedor não tem o Studio.
- **Proposta:** o servidor gera a cidade ao iniciar, a partir de `src/shared/Config/Cidade.luau`. O cálculo do layout fica em `src/shared/Cidade/Layout.luau`, um módulo puro e determinístico (semente fixa) testado com Lune; `src/server/Cidade/Construtor.luau` transforma o layout em partes no Workspace.
- **Consequências:** visual inicial simples (blocos); a cidade só aparece ao dar Play. Arte detalhada pode vir depois por cima do mesmo layout (híbrido).
- **Alternativas:** cidade feita à mão no Studio; híbrido desde já.

---

## D-003 — O servidor manda no movimento (Server Authority)
- **Status:** Aprovada (PO, 2026-12-23)
- **Data:** 2026-12-23
- **Issue:** #3 (decidida junto com a M02; sem issue própria)
- **Contexto:** a M02 pede movimento validado no servidor, sem confiar no cliente.
- **Proposta:** usar o modo Server Authority do Roblox (`Workspace.AuthorityMode = Server`, no `default.project.json`). O jogador só manda quais teclas apertou; servidor e cliente rodam a mesma simulação (`src/shared/Simulacao`), e o cliente prevê o resultado para responder na hora.
- **Consequências:** o modo liga outras configurações (StreamingEnabled, sinais adiados, Input Action System). Todo código de jogo que mexe no OVNI tem que ficar em `src/shared/Simulacao` e seguir as regras do topo do arquivo. O modo é novo no Roblox e pode mudar.
- **Alternativas:** o cliente move o OVNI e o servidor só confere (mais simples, mais fácil de trapacear).

---

## D-004 — Guerra entre equipes em cenários reais
- **Status:** Aprovada (PO, 2026-12-24)
- **Data:** 2026-12-24
- **Issue:** #32
- **Contexto:** o PO pediu cenários reais, visual realista e uma luta entre equipes adversárias, perto da série que inspira o jogo. A licença da série está sendo tratada pelo PO em paralelo.
- **Proposta:** duas equipes (os invasores, com os nossos 26 OVNIs, contra a defesa da Terra), com o computador completando os times. Um cenário real por missão, começando por Nova York. Enquanto não houver licença, nomes, personagens, naves e músicas são criações nossas ou de uso permitido, guardados separados do código para poderem ser trocados depois.
- **Consequências:** o objetivo do jogo passa de "destruir a cidade" para "vencer a outra equipe"; o GDD muda quando as equipes chegarem. Com a licença em mãos, a troca segue o que ela permitir.
- **Alternativas:** copiar a série desde já (risco de o Roblox tirar o jogo do ar); manter só o jogador contra a cidade.
