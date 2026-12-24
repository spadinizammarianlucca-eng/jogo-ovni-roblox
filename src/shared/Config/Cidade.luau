-- Configuração da cidade: Nova York (M01, M12).

return {
	-- Semente do gerador: a mesma semente gera sempre a mesma cidade.
	semente = 2026,

	-- Grade de quarteirões.
	quarteiroesX = 6,
	quarteiroesZ = 6,
	tamanhoQuarteirao = 80, -- studs
	larguraRua = 24, -- studs
	alturaCalcada = 1, -- studs

	-- Prédios por quarteirão: lotesPorLado x lotesPorLado.
	lotesPorLado = 2,
	recuo = 3, -- margem entre o prédio e a borda do lote, em studs

	-- Alturas dos prédios.
	alturaMin = 20,
	alturaMax = 170,
	-- 0 = alturas totalmente aleatórias; 1 = só depende da distância ao centro.
	pesoCentro = 0.6,

	-- Tipos de alvo por altura. Vida e pontos aprovados pelo PO na M04.
	-- As alturas cresceram na M12, na mesma proporção: a quantidade de cada tipo quase não muda.
	tipos = {
		{ nome = "Pequeno", alturaAte = 55, vida = 100, pontos = 10 },
		{ nome = "Medio", alturaAte = 112, vida = 250, pontos = 25 },
		{ nome = "Grande", alturaAte = math.huge, vida = 500, pontos = 50 },
	},

	-- Pontos de entrada do OVNI no céu.
	spawns = {
		quantidade = 4,
		altura = 230,
	},

	-- Teto do voo (usado na M02).
	alturaLimiteVoo = 350,
}
