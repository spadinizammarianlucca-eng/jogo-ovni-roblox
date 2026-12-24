-- A batalha entre as equipes (M21). Números explicados no GDD.

return {
	-- Acertar naves
	raioNave = 9, -- a que distância do centro da nave o tiro conta como acerto, em studs
	ajudaMira = 0.03, -- quanto esse raio cresce por stud de distância ao mirar (só para jogadores)
	danoPoderEmNave = 0.3, -- laser e bomba foram feitos para derrubar prédios; em naves tiram só esta parte
	maxDoPoder = 0.5, -- e nunca mais do que esta parte da vida máxima de uma nave

	-- Pontos
	pontosPorVida = 0.4, -- derrubar uma nave vale esta parte da vida máxima dela
	segundosProtecao = 10, -- de quanto em quanto tempo a União da Terra ganha pontos pela cidade
	pontosProtecao = 20, -- com a cidade inteira; se metade caiu, vale metade

	-- Naves do computador: completam cada equipe até este tamanho, ou até o tamanho da outra equipe.
	navesPorEquipe = 4,
	maxNavesPorEquipe = 6,
	robo = {
		dano = 0.3, -- parte do dano normal, em naves
		danoPredio = 0.5, -- e em prédios e torres
		intervaloTiro = 0.7, -- segundos
		erroGraus = 8, -- quanto a mira pode errar para cada lado, num alvo parado
		erroPorVelocidade = 0.012, -- cada stud por segundo do alvo aumenta o erro nesta parte: quem se mexe escapa
		alcance = 260, -- studs
		recargaPoder = 3, -- quantas vezes mais demorada que a de um jogador
		distancia = 90, -- a que distância do alvo gosta de ficar, em studs
		alturaMin = 185, -- acima do prédio mais alto, para nunca bater
		alturaMax = 270,
		pertoDemais = 60, -- quem está atacando prédios só briga com inimigos mais perto que isto
		maxNoMesmo = 2, -- quantas naves do computador podem perseguir a mesma nave do computador
		maxNoJogador = 1, -- e o mesmo jogador
	},
}
