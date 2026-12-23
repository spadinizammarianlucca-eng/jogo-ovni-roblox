# GDD — Documento de design do jogo

> Rascunho. Números e mecânicas marcados *(a definir)* precisam de aprovação do PO.

## Conceito
O jogador é um **OVNI** que invade uma cidade. Voa sobre ruas e prédios, ataca alvos para ganhar pontos e sobrevive às defesas da cidade, que ficam mais fortes ao longo da rodada.

## Público e plataforma
- Roblox; PC primeiro, com plano para mobile e gamepad *(a definir)*.

## Loop principal
1. Escolher a classe de OVNI.
2. Entrar na cidade pelo céu.
3. Destruir/atacar alvos → ganhar pontos.
4. Desviar e reagir às defesas.
5. Fim da rodada → placar → progresso salvo.

## Classes
| Classe | Velocidade | Vida | Habilidade | Recarga |
|---|---|---|---|---|
| Scout | Alta | Baixa | Invisibilidade temporária | *(a definir)* |
| Hunter | Média | Média | Laser que persegue o alvo | *(a definir)* |
| Destroyer | Baixa | Alta | Bomba de plasma em área | *(a definir)* |

Novas classes serão adicionadas depois do MVP; a configuração de classes deve ser um módulo de dados (ver M03).

## Cidade
- Quarteirões, ruas, prédios de alturas variadas *(layout a definir na M01)*.
- Prédios e objetos com vida e valor em pontos *(a definir)*.

## Pontuação
- Pontos por alvo destruído *(valores a definir na M04)*.
- Calculada no servidor.

## Defesa da cidade
- Torres antiaéreas e outras defesas *(a definir na M05)*.
- Dificuldade crescente durante a rodada.

## Progresso salvo
- O que salvar *(a definir na M06)*: ex. pontuação máxima, classes desbloqueadas, moeda.

## Fora do MVP (ideias)
Ver [BACKLOG.md](BACKLOG.md).
