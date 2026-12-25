-- O cargueiro dos invasores (M23): ajuda a equipe que ataca a cidade quando ela está perdendo. Explicado no GDD.
-- As medidas em { x, y, z } são do modelo pequeno (a frente é -z); o jogo multiplica por "escala".

return {
	classe = "Cargueiro", -- o modelo 3D usado
	escala = 8, -- quantas vezes maior que o OVNI Cargueiro

	-- Quando vem
	diferenca = 25, -- pontos que os invasores precisam estar atrás
	esperaInicial = 20, -- segundos de rodada antes de ele poder vir
	vezes = 2, -- no máximo, por rodada
	intervalo = 30, -- segundos entre ele ir embora e poder voltar
	sobraDepois = 15, -- e só se ainda der tempo de ir embora e sobrar isto

	-- Onde fica parado, virado para o centro da cidade.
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
	canhoes = { { 0, -0.7, -6.9 }, { 4.9, 0.3, -6.4 }, { -4.9, 0.3, -6.4 } },
	carregar = 1.5, -- segundos juntando energia antes de disparar
	alcance = 600, -- studs
	velocidadeMira = 50, -- studs por segundo: uma nave que se mexe consegue escapar
	trocaAlvo = 3.5, -- segundos no mesmo alvo
	raioLaser = 9, -- a que distância do laser uma nave se machuca
	intervaloDano = 0.25, -- segundos
	danoNave = 40, -- por segundo, em cada canhão
	danoPredio = 60, -- por segundo, em cada canhão

	-- Os dois portões de cima, de onde sai o enxame.
	portoes = { { 5.2, 3, 0.6 }, { -5.2, 3, 0.6 } },
	abrir = 1.5, -- segundos até abrir (e para fechar, no fim da fase)

	enxame = {
		classe = "Vigia",
		quantidade = 10,
		intervalo = 0.5, -- segundos entre uma navezinha e outra
		escala = 0.45, -- tamanho, comparado com o OVNI normal
		vida = 30,
		forca = 0.25, -- parte do dano que uma nave do computador tira
		subida = 45, -- velocidade ao sair do portão, em studs por segundo
	},
}
