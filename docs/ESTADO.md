# Estado do projeto

## Agora
- **Missão atual:** M27 — Cargueiro da União da Terra (#62)
- **Branch:** `m27-cargueiro-da-terra`
- **Situação:** pronta e testada no Studio; PR #63 aguardando a aprovação do PO
- **Próxima missão:** M28 — missões, compra e desbloqueio de naves (proposta de preços feita ao PO)
- **Bloqueios:** nenhum
- **Decisões pendentes:** PR #13

## Checkpoints
<!-- Mais recente no topo. Formato: data — missão — o que mudou — testado/não testado — próximo passo -->

### 2026-12-26 — M27 pronta para aprovação
- As 3 malhas do Transportador foram enviadas com a permissão do PO e estão no jogo.
- Os cargueiros vêm 3 vezes por rodada; as navezinhas que sobram somem quando os próximos chegam.
- **Testado / não testado:** ver docs/missoes/M27-cargueiro-da-terra.md.
- **Próximo passo:** PO jogar e aprovar o PR.

### 2026-12-25 — M27: a batalha dos cargueiros funciona
- M26 aprovada e juntada (PR #61).
- Nave nova desenhada no Blender: o Transportador (`arte/cargueiro_terra.py`). Os cargueiros das duas equipes chegam juntos.
- **Testado / não testado:** ver docs/missoes/M27-cargueiro-da-terra.md. Um teste do Lune falha até o modelo ser enviado.
- **Próximo passo:** PO permitir o envio do modelo; testar com ele e abrir o PR.

### 2026-12-25 — M26 pronta para aprovação
- M25 aprovada e juntada (PR #59).
- O PO quase não via o cargueiro: ele só vinha com os invasores perdendo. Agora vem pelo relógio, a cada 55 segundos.
- **Testado / não testado:** ver docs/missoes/M26-cargueiro-a-cada-55-segundos.md.
- **Próximo passo:** PO jogar e aprovar o PR.

### 2026-12-25 — M25 pronta para aprovação
- M24 aprovada e juntada (PR #57), com os números das naves-mãe.
- Pedido do PO: o cargueiro e as naves-mãe vêm mais cedo e com menos diferença de pontos, e o cargueiro pode vir 2 vezes por rodada.
- **Testado / não testado:** ver docs/missoes/M25-naves-gigantes-mais-vezes.md.
- **Próximo passo:** PO jogar e aprovar o PR.

### 2026-12-24 — M24 pronta para aprovação
- As 3 malhas do Encouraçado foram enviadas com a permissão do PO e estão no jogo.
- **Testado / não testado:** ver docs/missoes/M24-naves-mae.md.
- **Próximo passo:** PO jogar e aprovar o PR.

### 2026-12-24 — M24: a batalha funciona
- M23 aprovada e juntada (PR #55), com os números do cargueiro.
- As duas naves-mãe, escudo, evacuação, laser gigante, queda e destroço, para os dois lados. Dá para salvar a nave-mãe.
- Nave nova desenhada no Blender: o Encouraçado, da Terra.
- **Testado / não testado:** ver docs/missoes/M24-naves-mae.md. Um teste do Lune falha até o modelo ser enviado.
- **Próximo passo:** PO permitir o envio do modelo; testar com ele e abrir o PR.

### 2026-12-24 — M23 pronta para aprovação
- M22 aprovada e juntada (PR #53), com os números da tecnologia.
- O PO pediu os eventos de virada: o cargueiro (M23) e as naves-mãe (M24) passam na frente das missões e da compra de naves.
- Quando os invasores estão perdendo, um cargueiro gigante chega por warp, ataca com 3 lasers, solta 10 navezinhas e vai embora por warp.
- **Testado / não testado:** ver docs/missoes/M23-cargueiro.md.
- **Próximo passo:** PO jogar e aprovar o PR.

### 2026-12-24 — M22 pronta para aprovação
- M21 aprovada e juntada (PR #51), com os números da batalha.
- Invasores derrubados soltam pedaços; a União da Terra pega e sobe de nível, com tiros e vida mais fortes. Barra e avisos para as duas equipes.
- **Testado / não testado:** ver docs/missoes/M22-tecnologia-capturada.md.
- **Próximo passo:** PO jogar e aprovar o PR.

### 2026-12-24 — M21 pronta para aprovação
- M20 aprovada e juntada (PR #49), com os números das 6 naves.
- Tiros e poderes entre as equipes, pontos por equipe, vencedor da rodada, naves do computador e marcas em cima das naves.
- Só a nave do próprio jogador tem luz de verdade: a luz em todas deixava o jogo lento.
- **Testado / não testado:** ver docs/missoes/M21-batalha.md.
- **Próximo passo:** PO jogar e aprovar o PR.

### 2026-12-24 — M20 pronta para aprovação
- M19 aprovada e juntada (PR #47).
- Escolha de equipe, regras das torres e da cidade, e 6 naves da União da Terra no jogo (18 malhas enviadas com a permissão do PO).
- **Testado / não testado:** ver docs/missoes/M20-duas-equipes.md.
- **Próximo passo:** PO aprovar o PR; depois, M21 (a batalha).

### 2026-12-24 — M19 (pronta para o PO testar)
- As 45 malhas foram enviadas com a permissão do PO e estão no jogo (`arte/malhas.json`, `Modelos.luau`).
- **Testado / não testado:** ver docs/missoes/M19-ovnis-com-listras-detalhados.md.
- **Próximo passo:** PO testar e aprovar o PR.

### 2026-12-24 — M19 (parcial)
- Os 15 OVNIs com listras redesenhados com muito mais detalhes: `arte/detalhados1.py`.
- **Testado / não testado:** ver docs/missoes/M19-ovnis-com-listras-detalhados.md.
- **Próximo passo:** com a permissão do PO, enviar as 45 malhas e testar no jogo.

### 2026-12-24 — M18 concluída
- PR #45 aprovado pelo PO e juntado na `main`; issue #44 fechada.
- **Testado:** StyLua, Lune (129) e Rojo na `main` depois da junção.
- **Próximo passo:** PO escolher entre os 15 OVNIs com listras e as duas equipes.

### 2026-12-24 — M18
- As 33 malhas foram enviadas à conta do PO, com autorização dele, e os 11 OVNIs sem listra novos estão no jogo.
- **Testado / não testado:** ver docs/missoes/M18-ovnis-sem-listra-detalhados.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M18 (parcial)
- O PO pediu os OVNIs mais parecidos com os da série, sem serem iguais. Desenho nosso (D-004), com muito mais detalhes: `arte/detalhados0.py`.
- **Testado / não testado:** ver docs/missoes/M18-ovnis-sem-listra-detalhados.md.
- **Próximo passo:** com a permissão do PO, enviar as 33 malhas e testar no jogo.

### 2026-12-24 — M17 concluída
- PR #43 aprovado pelo PO e juntado na `main`; issue #42 fechada.
- **Testado:** StyLua, Lune (129) e Rojo na `main` depois da junção.
- **Próximo passo:** M18, duas equipes, quando o PO disser para começar.

### 2026-12-24 — M17
- As 12 malhas foram enviadas à conta do PO, com autorização dele, e os 4 exclusivos estão no jogo, num grupo próprio da tela de escolha.
- **Testado / não testado:** ver docs/missoes/M17-ovnis-exclusivos.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M17 (parcial)
- O PO escolheu fazer os OVNIs exclusivos antes das duas equipes. Desenhados Eclipse, Dragão, Samurai e Fantasma (`arte/exclusivos.py`).
- **Testado / não testado:** ver docs/missoes/M17-ovnis-exclusivos.md.
- **Próximo passo:** com a permissão do PO, enviar as malhas e colocar no jogo.

### 2026-12-24 — M16 concluída
- PR #41 aprovado pelo PO e juntado na `main`; issue #40 fechada.
- **Testado:** StyLua, Lune (128) e Rojo na `main` depois da junção.
- **Próximo passo:** M17, duas equipes, quando o PO disser para começar.

### 2026-12-24 — M16
- O rio não passa mais por baixo da cidade, as nuvens saíram e a linha do horizonte sumiu. Ganho de 6% a 10% em quadros por segundo.
- **Testado / não testado:** ver docs/missoes/M16-cidade-mais-leve.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M14 e M15 concluídas
- PRs #38 e #39 aprovados pelo PO e juntados na `main`; issues #36 e #37 fechadas.
- **Testado:** StyLua, Lune (126) e Rojo na `main` depois de cada junção.
- **Próximo passo:** M16, deixar a cidade mais leve, quando o PO disser para começar.

### 2026-12-24 — M15
- As 78 malhas novas foram enviadas à conta do PO, com autorização dele, e os 26 OVNIs novos estão no jogo.
- O metal ficou cor de aço, sem o tom bege.
- **Testado / não testado:** ver docs/missoes/M15-ovnis-redesenhados.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M15 (parcial)
- O PO aprovou o estilo do piloto. Os 26 OVNIs foram redesenhados com placas, turbinas, canhões, cascos e asas novos (`arte/realista.py`).
- **Testado:** exportação no Blender; as 78 peças têm até 20 mil triângulos e cabem no tamanho antigo.
- **Não testado:** nada disso está no Roblox; falta medir a velocidade do jogo.
- **Próximo passo:** com a permissão do PO, enviar as malhas, atualizar `Modelos.luau` e testar.

### 2026-12-24 — M14
- Abertura testada no Studio, da entrada até o OVNI voar.
- **Testado / não testado:** ver docs/missoes/M14-abertura-nova-york.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M14 (parcial)
- Ao entrar, a câmera dá a volta em Nova York, com o nome, a missão e o botão Começar; depois vem a escolha do OVNI. O nome aparece de novo quando o OVNI nasce.
- **Testado:** StyLua, Lune e Rojo no Windows.
- **Não testado:** nada disso foi visto no Studio ainda.
- **Próximo passo:** testar no Studio e abrir o PR.

### 2026-12-24 — M13 concluída
- PR #35 aprovado pelo PO e juntado na `main`; issues #34 e #25 fechadas.

### 2026-12-24 — M13
- As 8 imagens foram enviadas à conta do PO, com autorização dele, e os 26 OVNIs ganharam metal gasto.
- A velocidade ficou igual à da M12. A #25 (câmera) fecha neste PR: não se repetiu.
- **Testado / não testado:** ver docs/missoes/M13-naves-realistas.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M13 (parcial)
- `arte/texturas.py` desenha o metal gasto; efeitos novos em `src/shared/Efeitos/Ovni.client.luau`.
- **Testado:** no Studio, com 1 jogador: faíscas e fumaça com pouca vida, luz na cor da classe, e a câmera voltou com o OVNI depois da explosão (#25). A luz e a fumaça foram ajustadas depois desse teste.
- **Não testado:** as texturas dentro do Roblox (só numa prévia no Blender) e os ajustes de luz e fumaça.
- **Próximo passo:** autorização do PO para enviar as imagens.

### 2026-12-24 — M12 concluída
- PR #33 aprovado pelo PO e juntado na `main`; issue #31 fechada. D-004 (#32) aprovada pelo PO.

### 2026-12-24 — M12
- O PO mudou o rumo: cenários reais e guerra entre equipes (D-004, proposta). O jogo publicado continua o da M06, a pedido do PO.
- Primeiro cenário, Nova York em guerra: prédios, ruas, rio, ponte, frota, fumaça, fogo e escombros.
- Ficou mais pesado que a M11 (números no arquivo da missão).
- **Testado / não testado:** ver docs/missoes/M12-nova-york.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M11 concluída
- PR #30 aprovado pelo PO e juntado na `main`; issue #29 fechada.

### 2026-12-24 — M11
- 3 OVNIs de 5 listras feitos no Blender. Os 26 planejados estão prontos.
- Tela de escolha: modelos altos agora cabem inteiros na janelinha.
- Câmera presa (#25): não se repetiu em 3 partidas novas; a causa provável é a ferramenta de teste, não o jogo.
- **Testado / não testado:** ver docs/missoes/M11-ovnis-5-listras.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M10 concluída
- PR #28 aprovado pelo PO e juntado na `main`; issue #27 fechada.

### 2026-12-24 — M10
- 6 OVNIs de 3 listras feitos no Blender, num grupo próprio da tela de escolha. São os mais fortes até agora.
- **Testado / não testado:** ver docs/missoes/M10-ovnis-3-listras.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M09 concluída
- PR #26 aprovado pelo PO e juntado na `main`; issues #23 e #24 fechadas.

### 2026-12-24 — M09
- 6 OVNIs de 1 listra feitos no Blender, com a listra acesa no capacete, num grupo próprio da tela de escolha.
- Corrigido o lado das peças de todos os OVNIs, inclusive os da M08 (#24).
- Achado um defeito antigo da câmera depois da primeira explosão (#25); fica para outro PR.
- **Testado / não testado:** ver docs/missoes/M09-ovnis-1-listra.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-24 — M08 concluída
- PR #22 aprovado pelo PO e juntado na `main`; issue #21 fechada.

### 2026-12-24 — M08
- 11 OVNIs feitos no Blender (`arte/`) dentro do jogo, no lugar dos três antigos; tela de escolha com os modelos em 3D; o OVNI agora vira para onde a câmera olha.
- O PO autorizou o envio dos modelos para a conta dele e a liberação da pasta `Ovnis-Blender` no Studio.
- **Testado / não testado:** ver docs/missoes/M08-ovnis-sem-listra.md.
- **Próximo passo:** PO jogar e dizer se aprova.

### 2026-12-23 — M07 concluída
- PR #20 aprovado pelo PO e juntado na `main`; issue #19 fechada.

### 2026-12-23 — M07
- Janelas, telhados, ruas enfeitadas e céu de começo da noite (horário escolhido pelo PO). Lugar, tamanho, vida e pontos dos prédios não mudaram.
- **Testado / não testado:** ver docs/missoes/M07-cidade-bonita.md.
- **Próximo passo:** PO jogar uma rodada e dizer se aprova.

### 2026-12-23 — M06 concluída
- PR #18 aprovado pelo PO e juntado na `main`; issue #7 fechada. O MVP está completo.

### 2026-12-23 — M06
- Recorde, totais e último OVNI salvos com DataStore; "Novo recorde!" no placar; avisos quando não dá para abrir ou salvar.
- **Testado / não testado:** ver docs/missoes/M06-hud-e-progresso.md.
- O PO publicou um jogo novo para os testes, e o recorde voltou ao sair e entrar.
- **Próximo passo:** PO jogar uma rodada, sair, entrar de novo e dizer se aprova.

### 2026-12-23 — M05 concluída
- PR #17 aprovado pelo PO e juntado na `main`; issue #6 fechada.

### 2026-12-23 — M05
- Torres que miram e atiram, vida do OVNI com recuperação e explosão, e mais torres a cada minuto, com os números aprovados pelo PO.
- **Testado / não testado:** ver docs/missoes/M05-defesa-da-cidade.md.
- **Próximo passo:** PO jogar uma rodada e dizer se aprova, principalmente a dificuldade.

### 2026-12-23 — M04 concluída
- PR #16 aprovado pelo PO e juntado na `main`; issue #5 fechada.

### 2026-12-23 — M04
- Tiro normal, prédios que perdem vida e desabam, pontos, rodada de 3 minutos e placar, com os números aprovados pelo PO.
- A câmera subiu um pouco, para o OVNI não tampar a mira.
- **Testado / não testado:** ver docs/missoes/M04-invasao-e-pontos.md.
- **Próximo passo:** PO jogar uma rodada e dizer se aprova.

### 2026-12-23 — M03 concluída
- PR #15 aprovado pelo PO e juntado na `main`; issue #4 fechada.

### 2026-12-23 — M03
- Três classes (Scout, Hunter, Destroyer) com os números aprovados pelo PO, tela de escolha, poder na tecla Q e recarga.
- **Testado / não testado:** ver docs/missoes/M03-classes.md.
- **Próximo passo:** PO jogar com as três classes e dizer se aprova.

### 2026-12-23 — M02 concluída
- PR #14 aprovado pelo PO e juntado na `main`; issue #3 fechada.

### 2026-12-23 — M02
- OVNI no lugar do personagem, voo com embalo (escolha do PO), limites do mapa, câmera e renascimento.
- D-003 (o servidor manda no movimento) aprovada pelo PO.
- **Testado / não testado:** ver docs/missoes/M02-voo.md.
- O PO voou e aprovou o embalo. Achou um defeito no reiniciar pelo Esc: corrigido e testado.
- **Próximo passo:** PO aprovar o merge do PR #14.

### 2026-12-23 — M01 concluída
- PR #11 aprovado pelo PO e juntado na `main`; issues #2 e #10 fechadas.

### 2026-12-23 — D-002 aprovada
- O PO aprovou a D-002 (cidade gerada por código). A issue #10 fecha com o merge do PR #11.
- Só documentos mudaram; nada novo para testar.
- **Próximo passo:** PO aprovar o layout e o merge do PR #11; decidir sobre o PR #13.

### 2026-12-23 — M01 rodada no Roblox Studio
- MCP oficial do Studio ligado ao Claude no computador do PO; Git instalado e projeto clonado.
- **Testado (pelo Claude, via MCP, com Play no Studio):** a cidade é construída e o personagem anda nela. Detalhes em docs/missoes/M01-cidade-base.md.
- **Não testado:** celular, vários jogadores e confirmação do PO.
- UFO INVASION não foi aberto nem alterado.
- **Próximo passo:** PO olhar a cidade e decidir sobre o layout, a D-002 (#10), o PR #13 e o PR #11.

### 2026-12-23 — Mudança para sessão local
- O trabalho continua numa sessão do Claude Code **no computador do PO** (modo Local), para ligar o Roblox Studio ao Claude pelo servidor MCP oficial do Studio.
- Pendente: ligar o MCP do Studio; testar a M01 (PR #11) no Studio; aprovação do PR #13, da D-002 (#10) e do PR #11.
- Cuidado: o MCP mexe no jogo aberto no Studio. O UFO INVASION tem que estar fechado.

### 2026-12-23 — Tarefa #12 (instruções simples) + teste da M01
- Pedido do responsável: o PO tem 12 anos; instruções sempre simples, com links e onde clicar. Regra no CLAUDE.md, guia `docs/COMO-TESTAR.md` e modelo de PR (PR #13).
- Esta sessão não pode criar releases no GitHub. Os arquivos de teste ficam na branch `testes`.
- Arquivo da M01: https://github.com/spadinizammarianlucca-eng/jogo-ovni-roblox/raw/testes/jogo-m01.rbxl. **Testado:** o link baixa (200) e o arquivo é idêntico ao gerado. **Não testado:** abrir no Studio.
- **Próximo passo:** PO testar a M01 seguindo o guia; aprovar PR #13, layout, D-002 e PR #11.

### 2026-12-23 — M01
- `default.project.json` (Rojo): `src/shared` → ReplicatedStorage.Shared, `src/server` → ServerScriptService.Server.
- Cidade gerada por código: configuração, gerador de layout puro, construtor no servidor, script `Main`.
- Testes com Lune em `tests/` e CI com três jobs: StyLua, testes (Lune) e build (Rojo). Os três passaram no PR #11.
- D-001 aprovada; D-002 proposta (#10).
- **Testado / não testado:** ver docs/missoes/M01-cidade-base.md.
- **Próximo passo:** PO testar no Studio, aprovar o layout e a D-002, e aprovar o merge.

### 2026-12-23 — M00 concluída
- PR #9 aprovado pelo PO e mergeado na `main`; issue #1 fechada.
- D-001 (Rojo) aprovada pelo PO; issue #8 fechada.

### 2026-12-23 — M00
- Criados README.md, CLAUDE.md, docs (ESTADO, GDD, BACKLOG, DECISOES, missoes/), modelos de issue/PR, CI com StyLua, `stylua.toml`.
- No GitHub: labels, milestone **MVP**, issues #1–#7 (missões) e #8 (decisão D-001).
- **Testado:** ver docs/missoes/M00-organizacao.md.
