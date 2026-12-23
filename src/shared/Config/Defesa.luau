-- Defesa da cidade e vida do OVNI (M05). Números explicados no GDD.

return {
	-- Torres
	alcance = 220, -- studs
	velocidadeTiro = 150, -- studs por segundo
	dano = 10,
	raioAcerto = 7, -- a que distância do centro do OVNI o tiro conta como acerto
	vidaTorre = 300,
	pontosTorre = 40,
	alturaTorre = 70, -- studs

	-- Cruzamentos a partir do centro da cidade, na ordem em que as torres aparecem: { ruas em X, ruas em Z }.
	cruzamentos = {
		{ -1, -1 },
		{ 1, 1 },
		{ -1, 1 },
		{ 1, -1 },
		{ 0, -2 },
		{ 0, 2 },
		{ -2, 0 },
		{ 2, 0 },
	},

	-- A dificuldade aumenta com o tempo de rodada, em segundos.
	niveis = {
		{ desde = 0, torres = 4, intervalo = 2 },
		{ desde = 60, torres = 6, intervalo = 1.5 },
		{ desde = 120, torres = 8, intervalo = 1 },
	},

	-- OVNI
	esperaRecuperar = 5, -- segundos sem levar tiro
	recuperaPorSegundo = 10,
	tempoRenascer = 5,
	tempoProtegido = 3,
}
