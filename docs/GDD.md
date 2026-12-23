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
| Scout | 110 | 70 | Invisibilidade por 5 s | 15 s |
| Hunter | 80 | 100 | Laser que persegue o alvo | 6 s |
| Destroyer | 55 | 180 | Bomba de plasma em área | 12 s |

Números aprovados pelo PO para começar; ficam em `src/shared/Config/Classes.luau`. Para criar uma classe, basta copiar um bloco desse arquivo.

- A escolha aparece ao entrar e no botão **Trocar OVNI**. Subir, descer e acelerar mudam na mesma proporção da velocidade.
- **Invisível:** os outros não veem o OVNI; o dono vê um fantasma.
- **Laser:** 220 studs/s; procura o prédio mais perto da mira, até 350 studs de distância e 45 graus para cada lado.
- **Bomba:** cai com o embalo do OVNI e explode num raio de 45 studs.
- A recarga continua valendo depois de reiniciar ou trocar de OVNI.

## Cidade (M01)
Gerada por código (D-002, aprovada) a partir de `src/shared/Config/Cidade.luau`. Valores atuais:

| Item | Valor |
|---|---|
| Grade | 6 × 6 quarteirões |
| Quarteirão | 80 × 80 studs, calçada de 1 stud |
| Rua | 24 studs |
| Tamanho total | 648 × 648 studs |
| Prédios | 4 por quarteirão (144 no total), base 32 × 32 studs |
| Altura | 16 a 120 studs; mais altos perto do centro (`pesoCentro = 0.6`) |
| Semente | 2026 (mesma semente = mesma cidade) |
| Spawns do OVNI | 4, em círculo, a 180 studs de altura |
| Teto do voo | 300 studs |
| Partes | 185 |

Tipos de alvo por altura (vida e pontos aprovados pelo PO na M04):

| Tipo | Altura até | Vida | Pontos | Quantos na semente 2026 |
|---|---|---|---|---|
| Pequeno | 40 | 100 | 10 | 8 |
| Medio | 80 | 250 | 25 | 105 |
| Grande | — | 500 | 50 | 31 |

Cada prédio tem a tag `AlvoCidade` e os atributos `Tipo`, `Vida`, `VidaMax` e `Pontos`. Os spawns têm a tag `SpawnOVNI`. A pasta `Workspace.Cidade` tem os atributos `LimiteMin` e `LimiteMax` (área do mapa, para a M02).

### Visual (M07)
- **Horário:** começo da noite, escolhido pelo PO. Céu roxo e laranja com um pouco de neblina.
- **Prédios:** tijolo, concreto ou vidro, com janelas acesas e apagadas, caixas d'água e antenas com luz vermelha.
- **Ruas:** faixas, árvores, postes e carros parados.
- **Só enfeite:** não param tiros nem o OVNI. Quando um prédio cai, os enfeites dele somem; voltam na rodada seguinte.
- São cerca de 6.700 peças simples, calculadas por `src/shared/Cidade/Decoracao.luau` e desenhadas no computador de cada jogador. Cores e quantidades em `src/shared/Config/Visual.luau`; luz e céu em `default.project.json`.

## Voo (M02)
O jogador nasce como OVNI num dos 4 pontos do céu. O voo tem **embalo** (escolha do PO): ao soltar as teclas, ele desliza um pouco antes de parar.

| Ação | Teclado | Controle |
|---|---|---|
| Frente, trás e lados | W A S D | Analógico esquerdo |
| Subir / descer | Espaço / Shift esquerdo | R2 / L2 |
| Girar a câmera | Botão direito do mouse ou setas | Analógico direito |
| Atirar | Segurar o botão esquerdo do mouse | R1 |
| Usar o poder | Q | X |
| Reiniciar | Botão na tela ou menu (Esc) | Menu |

"Frente" é para onde a câmera olha. Os números ficam em `src/shared/Config/Voo.luau`:

| Item | Valor |
|---|---|
| Velocidade máxima | 80 studs/s (subir e descer: 45); muda com a classe |
| Aceleração | 90 studs/s² |
| Freio (embalo) | 1,4; menor = desliza mais longe |
| Altura do centro do OVNI | 5 a 292 studs |
| Distância até a borda do mapa | 8 studs |

Celular: planejado (botões na tela para voar, subir e descer), ainda não feito.

## Invasão e pontos (M04)
O tiro vai para onde está o círculo no meio da tela. São 4 tiros por segundo, com alcance de 500 studs.

| Classe | Dano de cada tiro | Dano do poder |
|---|---|---|
| Scout | 20 | — |
| Hunter | 25 | Laser: 250 |
| Destroyer | 35 | Bomba: 250 em cada prédio dentro da explosão |

- Um prédio acertado mostra a vida; quando ela acaba, ele desaba. Os pontos vão para **quem derruba**.
- **Rodada:** 3 minutos. Começa quando alguém escolhe um OVNI e acaba antes se a cidade inteira cair.
- **Placar:** 15 segundos, em ordem de pontos. Nesse tempo os tiros não valem.
- Depois a cidade volta inteira, os pontos zeram e todos voltam para o céu.
- Vida, dano, pontos e tempo são calculados no servidor. Números em `src/shared/Config/Invasao.luau`, `Classes.luau` e `Cidade.luau`.

## Defesa da cidade
Feita na M05, com números aprovados pelo PO. Ficam em `src/shared/Config/Defesa.luau`.

**Torres antiaéreas**, nos cruzamentos das ruas:

| Item | Valor |
|---|---|
| Alcance | 220 studs |
| Tiro | bola de energia a 150 studs/s; tira 10 de vida |
| Vida da torre | 300 |
| Pontos para quem derruba | 40 |

A torre mira onde o OVNI vai estar se continuar reto: mudar de direção faz ela errar. Ela não vê OVNI invisível, protegido ou atrás de um prédio. Uma torre destruída só volta na próxima rodada.

| Tempo de rodada | Torres | Cada torre atira a cada |
|---|---|---|
| 1º minuto | 4 | 2 s |
| 2º minuto | 6 | 1,5 s |
| 3º minuto | 8 | 1 s |

**Vida do OVNI:**
- Depois de 5 segundos sem levar tiro, recupera 10 de vida por segundo.
- Sem vida, explode e volta para o céu em 5 segundos. Não perde pontos.
- Nasce protegido por 3 segundos.
- Reiniciar e trocar de OVNI não curam: a parte da vida que falta continua faltando.
- Os tiros das torres não valem durante o placar.
## Progresso salvo
Feito na M06; o que salvar foi aprovado pelo PO:
- Recorde de pontos numa rodada.
- Total de pontos, de alvos destruídos (prédios e torres) e de rodadas jogadas até o fim.
- Último OVNI usado, marcado na tela de escolha.

Regras:
- Salva no fim de cada rodada, quando o jogador sai e quando o servidor fecha.
- Quem sai no meio leva os pontos, mas a rodada não conta como jogada.
- O placar mostra "Novo recorde!" quando o jogador passa o seu melhor.
- Se o Roblox falhar, tenta 4 vezes. Se não der, avisa na tela, guarda os pontos e tenta de novo no próximo salvamento.
- Nunca grava por cima: sempre soma ao que já está salvo. Dados que o jogo não entende ficam como estão.
- As três classes continuam liberadas para todos.
- No Studio, o progresso fica separado do jogo de verdade.
## Fora do MVP (ideias)
Ver [BACKLOG.md](BACKLOG.md).
