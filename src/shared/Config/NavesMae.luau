-- A batalha das naves-mãe (M24): um evento grande que pode virar a rodada. Explicado no GDD.
-- "Defesa" é a nave-mãe da equipe que está perdendo: ela chega primeiro. "Ataque" é a da outra equipe.
-- As medidas em { x, y, z } são do modelo pequeno (a frente é -z); o jogo multiplica por "escala".

return {
	-- Modelos que não são de nenhuma classe e precisam ser carregados só para isto.
	modelos = { { id = "Encouracado", cor = { 70, 170, 255 }, casco = { 150, 170, 205 } } },

	naves = {
		Invasores = {
			modelo = "NaveMae",
			escala = 10,
			boca = { 0, 0, -9.6 }, -- de onde sai o laser gigante
			torres = { { 6, 1.5, -5 }, { -6, 1.5, -5 }, { 0, -4, 0 } },
			raio = 75, -- studs: o tiro que passa a esta distância do centro acerta
			repouso = 88, -- altura do destroço, depois que ela cai
			enxame = "Vigia",
		},
		Terra = {
			modelo = "Encouracado",
			escala = 8.5,
			boca = { 0, 0, -13.6 },
			torres = { { 6.4, 1.2, -4 }, { -6.4, 1.2, -4 }, { 0, 3, -3.5 } },
			raio = 75,
			repouso = 72,
			enxame = "Guardiao",
		},
	},

	-- Quando vem: no máximo uma vez por rodada, e nunca junto com o cargueiro.
	-- Os invasores precisam estar bem atrás, porque o cargueiro já os ajuda.
	diferenca = { Terra = 30, Invasores = 80 },
	esperaInicial = 21, -- segundos de rodada antes de poder vir. Um a mais que os cargueiros, que têm a vez aos 20
	sobraDepois = 10, -- e só se der tempo de terminar e sobrar isto

	altura = 330,
	distanciaDoCentro = 190, -- cada uma fica de um lado da cidade, de frente para a outra

	-- As fases, em ordem, em segundos. Depois da última, o destroço fica até a rodada acabar.
	fases = {
		{ nome = "Chegando", segundos = 4 }, -- a da defesa chega
		{ nome = "Protegendo", segundos = 10 }, -- e atira nos inimigos
		{ nome = "Rival", segundos = 4 }, -- a do ataque chega; a da defesa liga o escudo
		{ nome = "Evacuando", segundos = 11 }, -- saem navezinhas; é a hora de destruir a do ataque
		{ nome = "Laser", segundos = 5 },
		{ nome = "Queda", segundos = 8 }, -- a que perdeu cai, e a outra vai embora
	},
	carregarLaser = 1, -- segundos da fase do laser antes de ele sair
	quebrarEscudo = 3, -- e quando o escudo quebra
	segundosCaindo = 5,
	partida = 4, -- segundos da queda em que a vencedora começa a ir embora

	-- As torres da nave da defesa
	intervaloTiro = 1, -- segundos, em cada uma das 3 torres
	danoNave = 15,
	danoPredio = 40, -- só a dos invasores, quando não há nave para acertar
	alcance = 480, -- studs
	erroGraus = 1.5, -- quanto a mira erra num alvo parado
	erroPorVelocidade = 0.02, -- cada stud por segundo do alvo aumenta o erro nesta parte

	-- A nave do ataque pode ser destruída antes do laser.
	vida = 800,
	vidaPorJogador = 500, -- a mais, para cada jogador da defesa depois do primeiro
	pontosSalvar = 100, -- para quem dá o último tiro e para a equipe

	raioDoLaser = 18, -- studs: naves da defesa perto do laser se machucam
	danoDoLaser = 60, -- por segundo
	raioDaQueda = 95, -- os prédios até esta distância caem junto. Não valem pontos

	enxame = {
		quantidade = 6,
		intervalo = 0.6,
		escala = 0.45,
		vida = 30,
		forca = 0.25,
		subida = 20,
	},
}
