# GDD — Documento de design do jogo

> Rascunho. Números e mecânicas marcados *(a definir)* precisam de aprovação do PO.

## Conceito
O jogador é um **OVNI** que invade uma cidade. Voa sobre ruas e prédios, ataca alvos para ganhar pontos e sobrevive às defesas da cidade, que ficam mais fortes ao longo da rodada.

## Público e plataforma
- Roblox; PC primeiro, com plano para mobile e gamepad *(a definir)*.

## Loop principal
1. Ver a abertura do cenário (Nova York) e clicar em **Começar**.
2. Escolher a equipe e a nave.
3. Entrar na cidade pelo céu.
4. Destruir/atacar alvos → ganhar pontos.
5. Desviar e reagir às defesas.
6. Fim da rodada → placar → progresso salvo.

## Classes
| OVNI | Velocidade | Vida | Dano do tiro | Poder | Recarga |
|---|---|---|---|---|---|
| **Sem listra** | | | | | |
| Recruta | 80 | 100 | 25 | Laser (250) | 6 s |
| Vigia | 110 | 70 | 20 | Invisível por 5 s | 15 s |
| Estrela | 105 | 75 | 20 | Invisível por 5 s | 14 s |
| Fúria | 100 | 80 | 24 | Invisível por 4 s | 12 s |
| Lâmina | 90 | 90 | 26 | Laser (250) | 5 s |
| Foguete | 85 | 95 | 22 | Bomba, raio 35 | 9 s |
| Caranguejo | 70 | 140 | 27 | Bomba, raio 40 | 11 s |
| Artilheiro | 65 | 130 | 32 | Laser (250) | 7 s |
| Aranha | 60 | 160 | 30 | Bomba, raio 45 | 12 s |
| Canhão | 55 | 170 | 35 | Laser (350) | 8 s |
| Cargueiro | 55 | 180 | 35 | Bomba, raio 45 | 12 s |
| **1 listra** | | | | | |
| Falcão | 105 | 95 | 28 | Laser (250) | 5 s |
| Caçador | 95 | 110 | 34 | Invisível por 5 s | 12 s |
| Garra | 85 | 130 | 32 | Invisível por 6 s | 14 s |
| Bombardeiro | 80 | 125 | 26 | Bomba, raio 45 | 8 s |
| Vulcão | 70 | 150 | 36 | Laser (400) | 8 s |
| Aríete | 60 | 175 | 38 | Bomba, raio 50 | 11 s |
| **3 listras** | | | | | |
| Centurião | 100 | 125 | 34 | Laser (300) | 5 s |
| Polvo | 90 | 150 | 36 | Invisível por 7 s | 12 s |
| Trovão | 85 | 145 | 34 | Bomba, raio 45 | 7 s |
| Escorpião | 70 | 185 | 42 | Laser (450) | 7 s |
| Fortaleza | 55 | 220 | 40 | Bomba, raio 60 | 10 s |
| Colosso | 55 | 230 | 45 | Laser (500) | 9 s |
| **5 listras** | | | | | |
| General | 75 | 200 | 46 | Invisível por 8 s | 12 s |
| Titã | 65 | 240 | 50 | Laser (600) | 9 s |
| Nave-Mãe | 50 | 280 | 46 | Bomba, raio 70 | 11 s |
| **Exclusivos (M17)** | | | | | |
| Eclipse | 72 | 200 | 42 | Laser (450) | 8 s |
| Dragão | 88 | 160 | 34 | Bomba, raio 55 | 9 s |
| Samurai | 84 | 170 | 38 | Laser (350) | 6 s |
| Fantasma | 106 | 100 | 25 | Invisível por 7 s | 12 s |

Os números ficam em `src/shared/Config/Classes.luau`. Os sem listra (M08), de 1 listra (M09) e de 3 listras (M10) estão aprovados; os de 5 listras são da M11 e aguardam a aprovação do PO. As listras acesas no capacete mostram o grupo. Com eles, os 26 planejados estão feitos. Os quatro exclusivos são da M17: não têm listras, têm cor própria e ficam num grupo no alto da tela de escolha, com uma estrela. Por enquanto estão liberados para todos; como conseguir um ainda é decisão do PO.

- **Modelos:** feitos no Blender pelos programas da pasta `arte/`, com rosto de robô e nomes nossos. Cada um tem três malhas (Escuro, Metal e Luz) enviadas à conta do PO no Roblox; os números delas ficam em `arte/malhas.json`. Se um modelo não carregar, aparece um disco simples.
- **Caixa de colisão:** igual para todos, 11 × 4 × 11 studs. As pontas dos modelos maiores passam dela.
- A escolha aparece ao entrar e no botão **Trocar OVNI**. Subir, descer e acelerar mudam na mesma proporção da velocidade.
- **Invisível:** os outros não veem o OVNI; o dono vê um fantasma.
- **Laser:** 220 studs/s; procura o prédio mais perto da mira, até 350 studs de distância e 45 graus para cada lado.
- **Bomba:** cai com o embalo do OVNI e explode num raio de 35 a 50 studs, conforme o OVNI.
- A recarga continua valendo depois de reiniciar ou trocar de OVNI.

## Equipes (M20)
Depois de **Começar**, o jogador escolhe um lado. Dá para trocar em **Trocar OVNI** (ou **Trocar nave**) → **Trocar equipe**. Textos e cores em `src/shared/Config/Equipes.luau`.

| | Invasores | União da Terra |
|---|---|---|
| Naves | os 30 OVNIs | 6 naves humanas |
| Tiros na cidade | tiram vida de prédios e torres | não estragam nada |
| Torres | atiram neles | não atiram |
| Pontos | por prédio e torre | por invasor derrubado e pela cidade de pé |

A equipe vem da nave escolhida e é decidida no servidor. A lista de jogadores do Roblox mostra os dois lados. A batalha está logo abaixo.

Números da União da Terra (aprovados pelo PO):

| Nave | Velocidade | Vida | Dano do tiro | Poder | Recarga |
|---|---|---|---|---|---|
| Guardião | 85 | 110 | 26 | Laser (250) | 6 s |
| Relâmpago | 108 | 80 | 22 | Invisível por 5 s | 13 s |
| Gavião | 78 | 140 | 30 | Bomba, raio 45 | 8 s |
| Sentinela | 72 | 180 | 38 | Laser (400) | 7 s |
| Muralha | 56 | 230 | 44 | Laser (500) | 9 s |
| Comandante | 50 | 270 | 45 | Bomba, raio 65 | 11 s |

## Batalha entre as equipes (M21)
Números em `src/shared/Config/Batalha.luau` (aprovados pelo PO).

- Tiros, lasers e bombas de uma equipe machucam as naves da outra, nunca as da própria equipe. O servidor decide.
- Com uma nave inimiga perto do círculo, o tiro vai para ela. O laser persegue a nave, até ela explodir ou ficar invisível.
- Em naves, um poder tira 30% do dano normal, e nunca mais que metade da vida máxima da nave.

| Pontos | Quem ganha | Quanto |
|---|---|---|
| Derrubar uma nave | a equipe e o jogador que derrubou | 40% da vida máxima dela, de 5 em 5 |
| Torre derruba um invasor | União da Terra | igual |
| Destruir prédio ou torre | Invasores e o jogador | como antes |
| Proteger a cidade | União da Terra (só a equipe) | até 20 a cada 10 s; se metade da cidade caiu, 10 |

**Quem vence:** a equipe com mais pontos no fim dos 3 minutos. Se a cidade inteira cair, os Invasores vencem na hora. Pontos iguais: empate.

**Naves do computador:** completam cada equipe até 4 naves, ou até o tamanho da outra equipe (no máximo 6). Quando entra um jogador, sai uma delas.
- Usam as mesmas naves e poderes, menos os exclusivos. Tiram 30% do dano em naves e 50% em prédios, e os poderes demoram 3 vezes mais.
- Erram mais quando o alvo se mexe. Só uma por vez persegue cada jogador.
- Pelo menos metade dos invasores ataca a cidade.

**Marcas:** uma seta com a barra de vida em cima dos inimigos e um ponto em cima dos amigos, na cor da equipe. Nave invisível não tem marca.

## Tecnologia capturada (M22)
Ideia do PO. Números em `src/shared/Config/Tecnologia.luau` (aprovados pelo PO).

- Cada invasor derrubado solta 3 pedaços, que somem em 20 segundos (piscam nos últimos 5).
- As naves da União da Terra pegam chegando a 16 studs. Nos primeiros 4 segundos, só os jogadores podem pegar; depois, as naves do computador também, e uma por vez vai buscar.
- Cada pedaço vale 5 pontos para a equipe e para o jogador que pegou, e enche a barra de tecnologia, que as duas equipes veem.

| Nível | Pedaços na rodada | Dano dos tiros e poderes | Vida máxima |
|---|---|---|---|
| 1 | 6 | +15% | +15% |
| 2 | 16 | +30% | +30% |
| 3 | 30 | +45% | +45% |

- Vale para todas as naves da Terra, na hora. As torres não mudam. O limite de meia vida por poder continua valendo.
- O propulsor das naves da Terra fica mais forte a cada nível.
- Na rodada seguinte, a tecnologia volta do zero. O servidor decide tudo.

## Os cargueiros (M23, M27)
Ideia do PO. Números em `src/shared/Config/Cargueiro.luau`, aprovados pelo PO. O da União da Terra (M27) aguarda a aprovação dele.

Cada equipe tem o seu, e os dois chegam juntos, um de cada lado da cidade.


- **Quando vem:** a cada 55 segundos, sem depender dos pontos: aos 20, 75 e 130 segundos de rodada. Se as naves-mãe estiverem lutando na hora, eles vêm logo que elas terminarem, e a vez seguinte não atrasa. Só não vêm se faltarem menos de 37 segundos para a rodada acabar.
- **Chegada (4 s):** chegam por warp e param no alto, virados para o centro da cidade. O dos invasores é o OVNI Cargueiro, 8 vezes maior; o da Terra é o Transportador, nave nova. As duas equipes recebem um aviso, e uma placa na tela mostra onde está cada um.
- **Canhões (14 s):** junta energia por 1,5 segundo e liga 3 lasers contínuos. No dos invasores, o do meio ataca prédios e os dos lados preferem naves da Terra. No da Terra, os três só atacam invasores e nunca estragam a cidade. Cada laser escolhe uma nave diferente. A mira anda a 50 studs por segundo: quem se mexe escapa. Cada laser tira 40 de vida por segundo de uma nave e 60 de um prédio.
- **Portões (10 s):** abrem em cima, e de cada cargueiro saem 10 navezinhas (Vigia nos invasores e Guardião na Terra, com 45% do tamanho e 30 de vida). Elas atacam as naves inimigas, e as dos invasores também os prédios, com um quarto da força de uma nave do computador. Derrubar uma vale 10 pontos, e ela não solta pedaços nem volta.
- **Partida (4 s):** vai embora por warp. As navezinhas ficam até serem derrubadas, até os próximos cargueiros chegarem ou até a rodada acabar.
- Os cargueiros não podem ser derrubados, e as naves passam por eles. O que eles e os enxames derrubam dá pontos só para a equipe.

## A batalha das naves-mãe (M24)
Ideia do PO. Números em `src/shared/Config/NavesMae.luau` (aprovados pelo PO).

- **Quando vem:** com a União da Terra 30 pontos atrás, ou os invasores 80 (porque o cargueiro já os ajuda). Depois dos primeiros 21 segundos (aos 20 é a vez dos cargueiros) e faltando pelo menos 52 para a rodada acabar. No máximo uma vez por rodada, e nunca junto com o cargueiro.
- **Chegada (4 s):** a nave-mãe da equipe que está perdendo chega por warp. A da Terra é o Encouraçado; a dos invasores é o OVNI Nave-Mãe, 10 vezes maior.
- **Proteção (10 s):** 3 torres atiram, cada uma numa nave inimiga diferente, uma vez por segundo. Cada tiro tira 15 de vida; quem voa rápido escapa mais. A dos invasores atira em prédios quando não vê naves (40 de dano). As torres continuam atirando até o laser.
- **A rival (4 s):** a nave-mãe da outra equipe chega do outro lado da cidade, e a primeira liga um escudo.
- **Evacuação (11 s):** saem 6 navezinhas da rival, que junta energia. É a hora de destruí-la: ela tem 800 de vida, e mais 500 para cada jogador a mais na equipe atacada. Só jogadores miram nela.
- **Laser (5 s):** depois de 1 segundo sai o laser gigante; 2 segundos depois o escudo quebra. Naves da equipe atacada perto do laser perdem 60 de vida por segundo.
- **Queda (8 s):** a que perdeu explode e cai. Os prédios a até 95 studs caem junto, sem dar pontos. A que venceu vai embora por warp. O destroço fica até a rodada acabar, e as naves passam por ele.
- **Se salvarem a nave-mãe:** a rival cai no lugar dela, e quem deu o último tiro e a equipe ganham 100 pontos.
- O laser não acaba com a rodada.

## Cidade: Nova York (M01, M12)
Gerada por código (D-002, aprovada) a partir de `src/shared/Config/Cidade.luau`. Valores atuais:

| Item | Valor |
|---|---|
| Grade | 6 × 6 quarteirões |
| Quarteirão | 80 × 80 studs, calçada de 1 stud |
| Rua | 24 studs |
| Tamanho total | 648 × 648 studs |
| Prédios | 4 por quarteirão (144 no total), base 32 × 32 studs |
| Altura | 20 a 170 studs; mais altos perto do centro (`pesoCentro = 0.6`) |
| Semente | 2026 (mesma semente = mesma cidade) |
| Spawns do OVNI | 4, em círculo, a 230 studs de altura |
| Teto do voo | 350 studs |
| Partes | 185 |

Tipos de alvo por altura (vida e pontos aprovados pelo PO na M04):

| Tipo | Altura até | Vida | Pontos | Quantos na semente 2026 |
|---|---|---|---|---|
| Pequeno | 55 | 100 | 10 | 8 |
| Medio | 112 | 250 | 25 | 105 |
| Grande | — | 500 | 50 | 31 |

Cada prédio tem a tag `AlvoCidade` e os atributos `Tipo`, `Vida`, `VidaMax` e `Pontos`. Os spawns têm a tag `SpawnOVNI`. A pasta `Workspace.Cidade` tem os atributos `LimiteMin` e `LimiteMax` (área do mapa, para a M02).

### Abertura (M14)
Ao entrar, a câmera dá a volta na cidade, com o nome, a missão e o botão **Começar**. O nome aparece de novo quando o primeiro OVNI nasce. Textos em `src/shared/Config/Cenario.luau`.

### Visual (M12, M16)
- **Clima:** fim de tarde com névoa de guerra, fumaça e luz avermelhada; sem nuvens, sol nem lua à vista.
- **Prédios:** tijolo, pedra ou vidro, com escadas de incêndio, caixas d'água, topos em degraus e poucas janelas acesas. Parte deles está quebrada ou pegando fogo.
- **Ruas:** faixas, táxis, carros destruídos, crateras, entulho e painéis com marcas inventadas.
- **Em volta:** rio, píeres, ponte quebrada, prédios na outra margem e quatro naves invasoras paradas no céu.
- **Quando um prédio cai**, os enfeites afundam junto e ficam escombros até a rodada seguinte.
- **Só enfeite:** não param tiros nem o OVNI.
- São cerca de 11.200 peças simples, calculadas por `src/shared/Cidade/Decoracao.luau` e desenhadas no computador de cada jogador. Cores e quantidades em `src/shared/Config/Visual.luau`; luz e céu em `default.project.json`.

## Visual dos OVNIs (M13, M15, M18, M19)
- **Formato (M15):** placas separadas, canos, turbinas, canhões e cascos ou asas; cabeça menor, presa ao corpo por uma gola. Desenho nosso, feito em `arte/realista.py`.
- **Mais detalhes (M18, M19):** armas, lâminas, mísseis, cabos, torretas e enfeites de capacete, em `arte/detalhados0.py` (sem listra) e `arte/detalhados1.py` (com listras). As listras do capacete ficam sempre à vista.
- **Metal gasto:** blindagem com placas, rebites, tinta lascada, arranhões e ferrugem, igual em todos os OVNIs. Os exclusivos têm a blindagem pintada na cor deles (`casco` em `Classes.luau`).
- **Luz e jato** embaixo, na cor da classe.
- **Com menos de metade da vida**, solta fumaça e faíscas. Invisível, nada disso aparece.
- Só enfeite: não muda vida, dano nem velocidade. Ajustes em `src/shared/Config/Visual.luau`.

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

"Frente" é para onde a câmera olha, e o OVNI vira para esse lado (M08). Os números ficam em `src/shared/Config/Voo.luau`:

| Item | Valor |
|---|---|
| Velocidade máxima | 80 studs/s (subir e descer: 45); muda com a classe |
| Aceleração | 90 studs/s² |
| Freio (embalo) | 1,4; menor = desliza mais longe |
| Altura do centro do OVNI | 5 a 342 studs |
| Distância até a borda do mapa | 8 studs |

Celular: planejado (botões na tela para voar, subir e descer), ainda não feito.

## Invasão e pontos (M04)
O tiro vai para onde está o círculo no meio da tela. São 4 tiros por segundo, com alcance de 500 studs.

O dano de cada OVNI está na tabela de classes. A bomba tira 250 de cada prédio dentro da explosão.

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
- Todas as classes continuam liberadas para todos.
- No Studio, o progresso fica separado do jogo de verdade.
## Fora do MVP (ideias)
Ver [BACKLOG.md](BACKLOG.md).
