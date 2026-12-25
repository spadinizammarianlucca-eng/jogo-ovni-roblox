-- Os cargueiros: o dos invasores (M23) e o da União da Terra (M27). Chegam juntos, um de cada lado da cidade.
-- Explicado no GDD.
-- As medidas em { x, y, z } são do modelo pequeno (a frente é -z); o jogo multiplica por "escala".

return {
	-- Modelos que não são de nenhuma classe e precisam ser carregados só para isto.
	modelos = { { id = "Transportador", cor = { 70, 170, 255 }, casco = { 150, 170, 205 } } },

	-- canhoes: de onde saem os três lasers. portoes: os dois de cima, de onde sai o enxame.
	naves = {
		Invasores = {
			modelo = "Cargueiro",
			escala = 8,
			canhoes = { { 0, -0.7, -6.9 }, { 4.9, 0.3, -6.4 }, { -4.9, 0.3, -6.4 } },
			portoes = { { 5.2, 3, 0.6 }, { -5.2, 3, 0.6 } },
			enxame = "Vigia",
		},
		Terra = {
			modelo = "Transportador",
			escala = 6,
			canhoes = { { 0, -1.75, -11.3 }, { 4.9, -0.3, -8.5 }, { -4.9, -0.3, -8.5 } },
			portoes = { { 4.9, 2.75, -0.6 }, { -4.9, 2.75, -0.6 } },
			enxame = "Guardiao",
		},
	},

	-- Quando vem: pelo relógio da rodada, sem depender dos pontos (M26)
	esperaInicial = 20, -- segundos de rodada até a primeira vez
	intervalo = 55, -- segundos entre uma chegada e a outra
	sobraDepois = 5, -- e só se ainda der tempo de ir embora e sobrar isto

	-- Onde cada um fica parado, virado para o centro da cidade.
	altura = 325,
	distanciaDoCentro = 170,

	-- As fases, em ordem, em segundos.
	fases = {
		{ nome = "Chegando", segundos = 4 },
		{ nome = "Canhoes", segundos = 14 },
		{ nome = "Portoes", segundos = 10 },
		{ nome = "Partindo", segundos = 4 },
	},

	-- Os três canhões de laser contínuo.
	carregar = 1.5, -- segundos juntando energia antes de disparar
	alcance = 600, -- studs
	velocidadeMira = 50, -- studs por segundo: uma nave que se mexe consegue escapar
	trocaAlvo = 3.5, -- segundos no mesmo alvo
	raioLaser = 9, -- a que distância do laser uma nave se machuca
	intervaloDano = 0.25, -- segundos
	danoNave = 40, -- por segundo, em cada canhão
	danoPredio = 60, -- por segundo, em cada canhão. Só o dos invasores

	abrir = 1.5, -- segundos até os portões abrirem (e para fechar, no fim da fase)

	enxame = {
		quantidade = 10,
		intervalo = 0.5, -- segundos entre uma navezinha e outra
		escala = 0.45, -- tamanho, comparado com o OVNI normal
		vida = 30,
		forca = 0.25, -- parte do dano que uma nave do computador tira
		subida = 45, -- velocidade ao sair do portão, em studs por segundo
	},
}
