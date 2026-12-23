-- Classes de OVNI (M03). Para criar uma classe nova, copie um bloco e mude os números.
-- A ordem aqui é a ordem na tela de escolha. Números explicados no GDD.

return {
	{
		id = "Scout",
		descricao = "Rápido, mas aguenta pouco.",
		velocidade = 110, -- studs por segundo
		vida = 70,
		cor = { 70, 160, 255 },
		tiro = { dano = 20 },
		poder = {
			tipo = "Invisivel",
			nome = "Invisível",
			recarga = 15, -- segundos até poder usar de novo
			duracao = 5,
		},
	},
	{
		id = "Hunter",
		descricao = "Equilibrado. Bom em tudo.",
		velocidade = 80,
		vida = 100,
		cor = { 90, 255, 140 },
		tiro = { dano = 25 },
		poder = {
			tipo = "Laser",
			nome = "Laser",
			recarga = 6,
			dano = 250,
			velocidade = 220,
			alcance = 350, -- distância máxima para escolher um alvo
			cone = 45, -- quantos graus para cada lado da mira ele procura alvos
			tempoMax = 3, -- some depois deste tempo, em segundos
		},
	},
	{
		id = "Destroyer",
		descricao = "Lento, mas muito resistente.",
		velocidade = 55,
		vida = 180,
		cor = { 255, 80, 70 },
		tiro = { dano = 35 },
		poder = {
			tipo = "Bomba",
			nome = "Bomba de plasma",
			recarga = 12,
			dano = 250, -- em cada prédio dentro da explosão
			gravidade = 100,
			raio = 45, -- tamanho da explosão, em studs
			tempoMax = 6,
		},
	},
}
