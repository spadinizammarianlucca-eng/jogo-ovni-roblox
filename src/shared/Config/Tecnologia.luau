-- Tecnologia capturada (M22): a União da Terra pega pedaços dos invasores e fica mais forte. Explicado no GDD.

return {
	pedacosPorNave = 3, -- quantos cada invasor derrubado solta
	espalha = 14, -- a que distância da explosão eles ficam, em studs
	raioPegar = 16, -- a que distância uma nave da Terra pega o pedaço
	duracao = 20, -- segundos até o pedaço sumir
	maxNoMapa = 24,
	pontosPedaco = 5, -- para a equipe e para o jogador que pegou

	-- Total de pedaços na rodada para chegar aos níveis 1, 2 e 3.
	niveis = { 6, 16, 30 },
	danoPorNivel = 0.15, -- cada nível aumenta o dano das naves da Terra nesta parte
	vidaPorNivel = 0.15, -- e a vida máxima delas

	-- Naves do computador: só uma por vez vai buscar pedaços, e só os que estão perto dela.
	alcanceRobo = 130, -- studs
	esperaRobo = 4, -- segundos em que só os jogadores podem pegar um pedaço novo
}
