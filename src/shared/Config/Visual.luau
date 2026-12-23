-- Aparência da cidade (M07). Só enfeite: nada aqui muda vida, pontos ou tamanho dos prédios.
-- O céu e a luz do sol ficam no default.project.json.

return {
	-- Estilos de prédio. "chance" é por tipo de prédio; a soma de cada tipo deve dar 1.
	estilos = {
		{
			nome = "Tijolo",
			chance = { Pequeno = 0.6, Medio = 0.4, Grande = 0 },
			material = "Brick",
			cores = { { 150, 82, 66 }, { 170, 108, 80 }, { 122, 70, 64 } },
			alturaJanela = 3.6,
			larguraColuna = 3.4,
		},
		{
			nome = "Concreto",
			chance = { Pequeno = 0.4, Medio = 0.35, Grande = 0.4 },
			material = "Concrete",
			cores = { { 176, 168, 160 }, { 140, 146, 160 }, { 186, 160, 134 } },
			alturaJanela = 4.4,
			larguraColuna = 2.4,
		},
		{
			nome = "Vidro",
			chance = { Pequeno = 0, Medio = 0.25, Grande = 0.6 },
			material = "SmoothPlastic",
			cores = { { 66, 92, 124 }, { 58, 108, 116 }, { 84, 78, 124 } },
			alturaJanela = 6,
			larguraColuna = 0.8,
		},
	},

	-- Janelas
	alturaAndar = 8, -- studs
	janelasPorLado = 4,
	chanceAcesa = 0.18,
	corVidro = { 38, 46, 70 },
	coresAcesas = { { 236, 160, 78 }, { 226, 130, 60 }, { 240, 190, 120 } },

	-- Ruas
	chanceCarro = 0.45, -- em cada vaga
	coresCarro = { { 176, 48, 48 }, { 52, 92, 160 }, { 214, 214, 210 }, { 44, 46, 52 }, { 222, 170, 56 } },
	coresArvore = { { 62, 116, 66 }, { 78, 132, 70 }, { 52, 100, 72 } },
}
