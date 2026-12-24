-- Aparência de Nova York em guerra (M07, M12). Só enfeite: nada aqui muda vida, pontos ou tamanho dos prédios.
-- O céu e a luz do sol ficam no default.project.json.

return {
	-- Estilos de prédio. "chance" é por tipo de prédio; a soma de cada tipo deve dar 1.
	estilos = {
		{
			nome = "Tijolo",
			chance = { Pequeno = 0.75, Medio = 0.5, Grande = 0 },
			material = "Brick",
			cores = { { 118, 66, 52 }, { 138, 88, 66 }, { 96, 60, 52 }, { 150, 118, 92 } },
			alturaJanela = 4,
			larguraColuna = 3.2,
		},
		{
			nome = "Concreto",
			chance = { Pequeno = 0.25, Medio = 0.3, Grande = 0.5 },
			material = "Limestone",
			cores = { { 168, 158, 140 }, { 146, 140, 130 }, { 178, 160, 132 } },
			alturaJanela = 5.4,
			larguraColuna = 2.2,
		},
		{
			nome = "Vidro",
			chance = { Pequeno = 0, Medio = 0.2, Grande = 0.5 },
			material = "Metal",
			cores = { { 62, 70, 80 }, { 48, 54, 62 }, { 84, 88, 92 } },
			alturaJanela = 6.8,
			larguraColuna = 0.5,
		},
	},

	-- Janelas
	alturaAndar = 8, -- studs
	janelasPorLado = 5,
	chanceAcesa = 0.07, -- com a guerra, quase tudo está sem luz
	corVidro = { 30, 38, 48 },
	coresAcesas = { { 168, 104, 48 }, { 150, 88, 40 }, { 158, 124, 82 } },
	reflexoVidro = 0.12,

	-- A guerra
	chanceDano = 0.38, -- prédios com buracos e o topo quebrado
	chanceFogo = 0.3, -- entre os prédios quebrados, quantos pegam fogo
	limiteFogos = 14, -- fumaça demais pesa
	chanceCratera = 0.22, -- em cada trecho de rua
	chanceEntulho = 0.7,

	-- Ruas
	chanceCarro = 0.75, -- em cada vaga
	chanceCarroDestruido = 0.45,
	coresCarro = {
		{ 236, 176, 32 }, -- os táxis amarelos
		{ 236, 176, 32 },
		{ 236, 176, 32 },
		{ 40, 42, 48 },
		{ 160, 162, 164 },
		{ 110, 36, 34 },
		{ 44, 62, 92 },
	},
	coresArvore = { { 74, 78, 48 }, { 92, 84, 50 }, { 62, 70, 46 } },

	-- Painéis luminosos no centro. Marcas inventadas.
	quantosPaineis = 16,
	paineis = {
		{ texto = "PIZZA 24H", cor = { 150, 34, 28 } },
		{ texto = "HOTEL AURORA", cor = { 34, 74, 130 } },
		{ texto = "CINE GALAXY", cor = { 120, 32, 100 } },
		{ texto = "ABRIGO >>>", cor = { 150, 104, 22 } },
		{ texto = "TEATRO", cor = { 150, 148, 138 } },
		{ texto = "EVACUEM A CIDADE", cor = { 160, 24, 18 } },
		{ texto = "METRO", cor = { 28, 100, 62 } },
		{ texto = "JAZZ CLUB", cor = { 74, 44, 128 } },
	},

	-- Os OVNIs (M13)
	ovni = {
		luzAlcance = 26, -- studs que a luz do OVNI ilumina em volta
		luzForca = 0.8,
		danoAparece = 0.5, -- com menos vida que isto (0 a 1), começa a soltar fumaça e faíscas
	},

	-- Em volta da cidade
	corAgua = { 44, 50, 54 },
	fimDaAgua = 5500, -- studs; mais longe que isto a névoa esconde tudo
	prediosNoHorizonte = 130,
}
