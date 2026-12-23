-- Classes de OVNI (M08; as três da M03 saíram). Para criar uma classe nova, copie um bloco e mude os números.
-- A ordem aqui é a ordem na tela de escolha. O modelo 3D de cada id fica em Config/Modelos.
-- listras: quantas o capacete tem; é o grupo do OVNI. velocidade: studs por segundo.

-- recarga: segundos até poder usar de novo. duracao: segundos invisível.
local function invisivel(recarga: number, duracao: number)
	return { tipo = "Invisivel", nome = "Invisível", recarga = recarga, duracao = duracao }
end

local function laser(recarga: number, dano: number)
	return {
		tipo = "Laser",
		nome = "Laser",
		recarga = recarga,
		dano = dano,
		velocidade = 220,
		alcance = 350, -- distância máxima para escolher um alvo
		cone = 45, -- quantos graus para cada lado da mira ele procura alvos
		tempoMax = 3, -- some depois deste tempo, em segundos
	}
end

-- raio: tamanho da explosão, em studs.
local function bomba(recarga: number, raio: number)
	return {
		tipo = "Bomba",
		nome = "Bomba de plasma",
		recarga = recarga,
		dano = 250, -- em cada prédio dentro da explosão
		gravidade = 100,
		raio = raio,
		tempoMax = 6,
	}
end

return {
	{
		id = "Recruta",
		nome = "Recruta",
		listras = 0,
		descricao = "Equilibrado. Bom para começar.",
		velocidade = 80,
		vida = 100,
		cor = { 255, 150, 40 },
		tiro = { dano = 25 },
		poder = laser(6, 250),
	},
	{
		id = "Vigia",
		nome = "Vigia",
		listras = 0,
		descricao = "O mais rápido, mas aguenta pouco.",
		velocidade = 110,
		vida = 70,
		cor = { 255, 190, 60 },
		tiro = { dano = 20 },
		poder = invisivel(15, 5),
	},
	{
		id = "Estrela",
		nome = "Estrela",
		listras = 0,
		descricao = "Rápida e cheia de pontas.",
		velocidade = 105,
		vida = 75,
		cor = { 255, 90, 60 },
		tiro = { dano = 20 },
		poder = invisivel(14, 5),
	},
	{
		id = "Furia",
		nome = "Fúria",
		listras = 0,
		descricao = "Um inseto de metal que some e ataca.",
		velocidade = 100,
		vida = 80,
		cor = { 235, 230, 60 },
		tiro = { dano = 24 },
		poder = invisivel(12, 4),
	},
	{
		id = "Lamina",
		nome = "Lâmina",
		listras = 0,
		descricao = "Quatro lâminas e um laser ligeiro.",
		velocidade = 90,
		vida = 90,
		cor = { 255, 110, 30 },
		tiro = { dano = 26 },
		poder = laser(5, 250),
	},
	{
		id = "Foguete",
		nome = "Foguete",
		listras = 0,
		descricao = "Solta bombas menores, mais vezes.",
		velocidade = 85,
		vida = 95,
		cor = { 130, 210, 255 },
		tiro = { dano = 22 },
		poder = bomba(9, 35),
	},
	{
		id = "Caranguejo",
		nome = "Caranguejo",
		listras = 0,
		descricao = "Casco redondo e duas pinças.",
		velocidade = 70,
		vida = 140,
		cor = { 255, 130, 70 },
		tiro = { dano = 27 },
		poder = bomba(11, 40),
	},
	{
		id = "Artilheiro",
		nome = "Artilheiro",
		listras = 0,
		descricao = "Duas metralhadoras. Tiro forte.",
		velocidade = 65,
		vida = 130,
		cor = { 255, 170, 80 },
		tiro = { dano = 32 },
		poder = laser(7, 250),
	},
	{
		id = "Aranha",
		nome = "Aranha",
		listras = 0,
		descricao = "Quatro pernas e muita resistência.",
		velocidade = 60,
		vida = 160,
		cor = { 255, 200, 90 },
		tiro = { dano = 30 },
		poder = bomba(12, 45),
	},
	{
		id = "Canhao",
		nome = "Canhão",
		listras = 0,
		descricao = "Lento, com o laser mais forte.",
		velocidade = 55,
		vida = 170,
		cor = { 255, 80, 50 },
		tiro = { dano = 35 },
		poder = laser(8, 350),
	},
	{
		id = "Cargueiro",
		nome = "Cargueiro",
		listras = 0,
		descricao = "O mais resistente e o mais lento.",
		velocidade = 55,
		vida = 180,
		cor = { 255, 140, 20 },
		tiro = { dano = 35 },
		poder = bomba(12, 45),
	},
}
