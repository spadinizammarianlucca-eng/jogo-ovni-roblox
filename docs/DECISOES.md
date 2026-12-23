# Registro de decisões

Status possíveis: **Proposta** (aguarda PO) · **Aprovada** · **Rejeitada** · **Substituída**.
Só o PO muda uma decisão para Aprovada/Rejeitada.

---

## D-001 — Código em `src/` sincronizado com o Studio via Rojo
- **Status:** Proposta
- **Data:** 2026-12-23
- **Issue:** #8
- **Contexto:** o desenvolvedor (Claude Code) trabalha com arquivos e Git, sem acesso ao Roblox Studio. É preciso que o código seja revisável em PR e verificável em CI.
- **Proposta:** todo o código Luau fica em `src/` no repositório e é sincronizado com o Studio usando Rojo (`default.project.json` a criar quando aprovado). Formatação com StyLua, verificada no CI.
- **Consequências:** o PO precisa instalar Rojo e o plugin do Studio. Mapa e modelos grandes podem ficar no place do Studio; definir na M01.
- **Alternativas:** editar scripts direto no Studio (sem revisão em PR nem CI).
