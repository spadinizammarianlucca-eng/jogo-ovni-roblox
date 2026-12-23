-- Configuração da cidade base (M01).
-- Valores marcados como PROVISÓRIO aguardam definição do PO (GDD / M04).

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
	recuo = 4, -- margem entre o prédio e a borda do lote, em studs

	-- Alturas dos prédios.
	alturaMin = 16,
	alturaMax = 120,
	-- 0 = alturas totalmente aleatórias; 1 = só depende da distância ao centro.
	pesoCentro = 0.6,

	-- Tipos de alvo por altura. PROVISÓRIO: vida e pontos serão definidos na M04.
	tipos = {
		{ nome = "Pequeno", alturaAte = 40, vida = 100, pontos = 10 },
		{ nome = "Medio", alturaAte = 80, vida = 250, pontos = 25 },
		{ nome = "Grande", alturaAte = math.huge, vida = 500, pontos = 50 },
	},

	-- Pontos de entrada do OVNI no céu.
	spawns = {
		quantidade = 4,
		altura = 180,
	},

	-- Teto do voo (usado na M02).
	alturaLimiteVoo = 300,
}
