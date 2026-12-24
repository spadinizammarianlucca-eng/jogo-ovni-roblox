--!strict
-- Calcula os enfeites da cidade a partir do layout (M07, M12: Nova York em guerra).
-- Módulo PURO: não usa APIs do Roblox. Quem desenha é Shared/Efeitos/Cidade.client.luau.

local Layout = require("./Layout")

export type Cor = { number }

export type Peca = {
	centro: Layout.Vetor,
	tamanho: Layout.Vetor,
	cor: Cor,
	material: string,
	forma: string?, -- "Ball" ou "Cylinder" (em pé); sem forma é um bloco
	luz: number?, -- alcance da luz, em studs
	giro: Layout.Vetor?, -- em graus
	reflexo: number?,
	efeito: string?, -- "Fogo", "Fumaca" ou "Vapor": a peça some e solta partículas
	texto: string?, -- escrito na frente da peça (lado -Z, antes do giro)
}

export type Estilo = { nome: string, material: string, cor: Cor, alturaJanela: number, larguraColuna: number }

local Decoracao = {}

-- Quanto cada camada sai da parede. Camadas bem separadas não piscam de longe.
local SAI_VIDRO = 0.3
local SAI_ACESA = 0.6
local SAI_COLUNA = 1
local SAI_BURACO = 1.3

-- Com a qualidade gráfica baixa, o Roblox só calcula a névoa nos cantos de cada peça e some com as que estão longe.
-- Por isso, no chão, as peças são menores perto da cidade e do tamanho máximo do Roblox longe dela (em studs).
local PECA_PERTO = 750
local PECA_LONGE = 2048

local QUEIMADO = { 26, 24, 24 }
local ENTULHO = { { 104, 98, 90 }, { 82, 78, 74 }, { 122, 114, 104 }, { 96, 66, 54 } }

local function peca(
	x: number,
	y: number,
	z: number,
	tx: number,
	ty: number,
	tz: number,
	cor: Cor,
	material: string?,
	forma: string?,
	luz: number?
): Peca
	return {
		centro = { x = x, y = y, z = z },
		tamanho = { x = tx, y = ty, z = tz },
		cor = cor,
		material = material or "SmoothPlastic",
		forma = forma,
		luz = luz,
	}
end

local function girada(p: Peca, x: number, y: number, z: number): Peca
	p.giro = { x = x, y = y, z = z }
	return p
end

local function particulas(x: number, y: number, z: number, efeito: string): Peca
	local p = peca(x, y, z, 6, 1, 6, QUEIMADO)
	p.efeito = efeito
	return p
end

local function sorteador(config: any, numero: number): () -> number
	local aleatorio = Layout.novoAleatorio(config.semente * 1000 + numero)
	-- Sementes vizinhas começam com números parecidos; os primeiros são descartados.
	for _ = 1, 3 do
		aleatorio()
	end
	return aleatorio
end

local function sortear(lista: { any }, aleatorio: () -> number): any
	return lista[math.floor(aleatorio() * #lista) + 1]
end

function Decoracao.validar(visual: any): (boolean, string?)
	for _, tipo in { "Pequeno", "Medio", "Grande" } do
		local soma = 0
		for _, estilo in visual.estilos do
			soma += estilo.chance[tipo] or 0
		end
		if math.abs(soma - 1) > 1e-6 then
			return false, `as chances de {tipo} somam {soma}, e deviam somar 1`
		end
	end
	for _, estilo in visual.estilos do
		if estilo.alturaJanela >= visual.alturaAndar then
			return false, `a janela de {estilo.nome} é mais alta que o andar`
		end
	end
	return true, nil
end

-- O estilo de um prédio. O servidor pinta a parede; o cliente põe as janelas do mesmo estilo.
function Decoracao.estilo(predio: Layout.Predio, config: any, visual: any): Estilo
	local aleatorio = sorteador(config, predio.id)
	local sorte = aleatorio()
	local escolhido = nil
	for _, estilo in visual.estilos do
		local chance = estilo.chance[predio.tipo] or 0
		if chance > 0 then
			escolhido = estilo
			if sorte < chance then
				break
			end
			sorte -= chance
		end
	end
	return {
		nome = escolhido.nome,
		material = escolhido.material,
		cor = sortear(escolhido.cores, aleatorio),
		alturaJanela = escolhido.alturaJanela,
		larguraColuna = escolhido.larguraColuna,
	}
end

-- O prédio já estava quebrado antes da rodada? É só aparência: a vida dele é igual à dos outros.
function Decoracao.danificado(predio: Layout.Predio, config: any, visual: any): boolean
	return sorteador(config, 3000 + predio.id)() < visual.chanceDano
end

-- Quais prédios pegam fogo: { [id] = true }.
function Decoracao.emChamas(layout: Layout.LayoutCidade, config: any, visual: any): { [number]: boolean }
	local chamas, quantos = {}, 0
	for _, predio in layout.predios do
		local aleatorio = sorteador(config, 3000 + predio.id)
		-- O primeiro número é o mesmo que decide se o prédio está quebrado.
		local quebrado = aleatorio() < visual.chanceDano
		if quebrado and quantos < visual.limiteFogos and aleatorio() < visual.chanceFogo then
			chamas[predio.id] = true
			quantos += 1
		end
	end
	return chamas
end

local function escurecer(cor: Cor, quanto: number): Cor
	return { math.floor(cor[1] * quanto), math.floor(cor[2] * quanto), math.floor(cor[3] * quanto) }
end

-- Blocos quebrados espalhados em volta de um ponto do chão.
local function entulho(
	pecas: { Peca },
	x: number,
	chao: number,
	z: number,
	raio: number,
	quantos: number,
	maior: number,
	aleatorio: () -> number
)
	for _ = 1, quantos do
		local angulo = aleatorio() * math.pi * 2
		local longe = math.sqrt(aleatorio()) * raio
		local tamanho = maior * (0.35 + aleatorio() * 0.65)
		-- Mais perto do meio, mais alto o monte.
		local y = chao + tamanho * 0.25 + (1 - longe / raio) * maior * 0.5
		table.insert(
			pecas,
			girada(
				peca(
					x + math.cos(angulo) * longe,
					y,
					z + math.sin(angulo) * longe,
					tamanho,
					tamanho * 0.5,
					tamanho * 0.7,
					sortear(ENTULHO, aleatorio),
					"Concrete"
				),
				aleatorio() * 50 - 25,
				aleatorio() * 360,
				aleatorio() * 50 - 25
			)
		)
	end
end

-- Um rombo na fachada: fundo queimado, lajes quebradas e blocos soltos na beirada.
local function buraco(pecas: { Peca }, predio: Layout.Predio, y: number, aleatorio: () -> number)
	local meio = predio.tamanho.x / 2 + SAI_BURACO
	local emX = aleatorio() < 0.5
	local lado = if aleatorio() < 0.5 then -1 else 1
	local largo = 9 + aleatorio() * 9
	local alto = 9 + aleatorio() * 10
	local desvio = (aleatorio() - 0.5) * (predio.tamanho.x - largo)
	local function por(
		aoLado: number,
		altura: number,
		fora: number,
		tl: number,
		ty: number,
		tf: number,
		cor: Cor,
		material: string,
		torto: number?
	)
		local x = predio.centro.x + (if emX then lado * (meio + fora) else desvio + aoLado)
		local z = predio.centro.z + (if emX then desvio + aoLado else lado * (meio + fora))
		local p = peca(x, altura, z, if emX then tf else tl, ty, if emX then tl else tf, cor, material)
		if torto then
			p.giro = if emX then { x = torto, y = 0, z = 0 } else { x = 0, y = 0, z = torto }
		end
		table.insert(pecas, p)
	end
	por(0, y, -0.5, largo, alto, 1, QUEIMADO, "Slate")
	por(largo * 0.3, y + alto * 0.42, -0.6, largo * 0.7, alto * 0.5, 1, QUEIMADO, "Slate", 24)
	por(-largo * 0.32, y - alto * 0.4, -0.55, largo * 0.6, alto * 0.5, 1, QUEIMADO, "Slate", -28)
	for laje = -1, 1 do
		por(
			aleatorio() * 2 - 1,
			y + laje * alto * 0.3,
			0.1,
			largo * 0.8,
			0.8,
			0.8,
			ENTULHO[1],
			"Concrete",
			aleatorio() * 16 - 8
		)
	end
	for _ = 1, 3 do
		local canto = (if aleatorio() < 0.5 then -0.5 else 0.5) * largo
		por(
			canto,
			y + (aleatorio() - 0.5) * alto,
			0,
			2.6,
			2,
			1,
			sortear(ENTULHO, aleatorio),
			"Concrete",
			aleatorio() * 90
		)
	end
end

-- Telhado de um prédio inteiro.
local function telhado(pecas: { Peca }, predio: Layout.Predio, estilo: Estilo, piso: number, aleatorio: () -> number)
	local x, z = predio.centro.x, predio.centro.z
	local largura = predio.tamanho.x
	local cinza = { 104, 108, 112 }
	local cx = x + (aleatorio() - 0.5) * 14
	local cz = z + (aleatorio() - 0.5) * 14
	if predio.tipo == "Grande" and estilo.nome == "Concreto" then
		-- Arranha-céu dos anos 30: degraus e uma agulha.
		local y, lado = piso, largura * 0.78
		for degrau = 1, 3 do
			local alto = 11 - degrau * 2
			table.insert(pecas, peca(x, y + alto / 2, z, lado, alto, lado, estilo.cor, estilo.material))
			table.insert(pecas, peca(x, y + alto / 2, z, lado * 0.8, alto * 0.6, lado + 0.4, { 30, 38, 48 }, "Glass"))
			table.insert(pecas, peca(x, y + alto / 2, z, lado + 0.4, alto * 0.6, lado * 0.8, { 30, 38, 48 }, "Glass"))
			y += alto
			lado *= 0.68
		end
		table.insert(pecas, peca(x, y + 3, z, 5, 6, 5, cinza, "Metal", "Cylinder"))
		table.insert(pecas, peca(x, y + 15, z, 1.2, 20, 1.2, cinza, "Metal"))
		table.insert(pecas, peca(x, y + 25.5, z, 2, 2, 2, { 255, 50, 40 }, "Neon", "Ball"))
	elseif predio.tipo == "Grande" then
		table.insert(pecas, peca(x, piso + 4, z, largura * 0.7, 8, largura * 0.6, { 52, 56, 62 }, "Metal"))
		table.insert(pecas, peca(cx, piso + 18, cz, 0.8, 22, 0.8, { 70, 72, 80 }, "Metal"))
		table.insert(pecas, peca(cx, piso + 29.5, cz, 2, 2, 2, { 255, 50, 40 }, "Neon", "Ball"))
	elseif estilo.nome == "Tijolo" or aleatorio() < 0.4 then
		-- A caixa d'água de madeira, em cima de quatro pernas.
		for _, perna in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
			table.insert(
				pecas,
				peca(cx + perna[1] * 2.6, piso + 3, cz + perna[2] * 2.6, 0.5, 6, 0.5, { 48, 46, 46 }, "Metal")
			)
		end
		table.insert(pecas, peca(cx, piso + 9.5, cz, 8, 7, 8, { 104, 76, 56 }, "WoodPlanks", "Cylinder"))
		table.insert(pecas, peca(cx, piso + 13.4, cz, 6, 0.9, 6, { 74, 58, 48 }, "Wood", "Cylinder"))
		table.insert(
			pecas,
			peca(x - (cx - x), piso + 3, z - (cz - z), 7, 6, 6, escurecer(estilo.cor, 0.8), estilo.material)
		)
	else
		table.insert(pecas, peca(cx, piso + 1.5, cz, 7, 3, 5, cinza, "Metal"))
		table.insert(pecas, peca(x - (cx - x), piso + 1.2, z - (cz - z), 5, 2.4, 5, cinza, "DiamondPlate"))
		table.insert(pecas, peca(cx, piso + 3.2, cz, 3, 0.6, 3, { 60, 62, 66 }, "Metal", "Cylinder"))
	end
end

-- Janelas, telhado e estragos de um prédio.
function Decoracao.predio(predio: Layout.Predio, config: any, visual: any, emChamas: boolean?): { Peca }
	local pecas: { Peca } = {}
	local estilo = Decoracao.estilo(predio, config, visual)
	local quebrado = Decoracao.danificado(predio, config, visual)
	local aleatorio = sorteador(config, 1000 + predio.id)
	local x, z = predio.centro.x, predio.centro.z
	local largura = predio.tamanho.x
	local chao = predio.centro.y - predio.altura / 2
	local topo = chao + predio.altura
	local vao = largura / visual.janelasPorLado

	-- Uma faixa de vidro por andar dá a volta no prédio, e as colunas a dividem em janelas.
	-- O primeiro andar é a loja.
	local andares = math.floor((predio.altura - 2) / visual.alturaAndar)
	for andar = 2, andares do
		local y = chao + (andar - 0.5) * visual.alturaAndar
		local vidro = largura + SAI_VIDRO * 2
		local faixa = peca(x, y, z, vidro, estilo.alturaJanela, vidro, visual.corVidro, "Glass")
		faixa.reflexo = visual.reflexoVidro
		table.insert(pecas, faixa)
		-- Uma peça atravessa o prédio e acende a janela dos dois lados.
		for janela = 1, visual.janelasPorLado do
			local lado = (janela - 0.5) * vao - largura / 2
			local fundo = largura + SAI_ACESA * 2
			local alto = estilo.alturaJanela * 0.9
			if aleatorio() < visual.chanceAcesa then
				local cor = sortear(visual.coresAcesas, aleatorio)
				table.insert(pecas, peca(x + lado, y, z, vao * 0.8, alto, fundo, cor, "Neon"))
			end
			if aleatorio() < visual.chanceAcesa then
				local cor = sortear(visual.coresAcesas, aleatorio)
				table.insert(pecas, peca(x, y, z + lado, fundo, alto, vao * 0.8, cor, "Neon"))
			end
		end
	end

	local fundo = largura + SAI_COLUNA * 2
	for coluna = 0, visual.janelasPorLado do
		-- As colunas das pontas ficam para dentro, para fechar a quina do prédio.
		local ponta = coluna == 0 or coluna == visual.janelasPorLado
		local grossura = if ponta then math.max(estilo.larguraColuna, 1.4) else estilo.larguraColuna
		local lado = math.clamp(coluna * vao - largura / 2, -largura / 2 + grossura / 2, largura / 2 - grossura / 2)
		local y = predio.centro.y
		table.insert(pecas, peca(x + lado, y, z, grossura, predio.altura, fundo, estilo.cor, estilo.material))
		table.insert(pecas, peca(x, y, z + lado, fundo, predio.altura, grossura, estilo.cor, estilo.material))
	end

	-- Térreo: vitrine escura, com toldo ou placa por cima.
	local vitrine = largura + SAI_ACESA * 2
	table.insert(pecas, peca(x, chao + 3, z, vitrine, 5, vitrine, { 34, 34, 38 }, "Glass"))
	local loja = sortear({ { 92, 34, 30 }, { 34, 58, 48 }, { 40, 46, 70 }, { 74, 68, 60 } }, aleatorio)
	table.insert(pecas, peca(x, chao + 6.4, z, fundo + 1.2, 1.8, fundo + 1.2, loja, "Fabric"))

	-- Cornija, a moldura no alto dos prédios antigos.
	local beirada = fundo + 1.2
	table.insert(pecas, peca(x, topo - 0.4, z, beirada, 2.4, beirada, escurecer(estilo.cor, 0.75), estilo.material))
	local piso = topo + 0.8

	-- Escada de incêndio nos prédios de tijolo.
	if estilo.nome == "Tijolo" then
		local frente = if aleatorio() < 0.5 then -1 else 1
		local fz = z + frente * (largura / 2 + 1.6)
		local ex = x + (if aleatorio() < 0.5 then -1 else 1) * vao
		local ferro = { 30, 30, 32 }
		for andar = 2, andares do
			local y = chao + (andar - 1) * visual.alturaAndar + 1
			table.insert(pecas, peca(ex, y, fz, 9, 0.3, 2, ferro, "DiamondPlate"))
			if andar < andares then
				local inclina = if andar % 2 == 0 then 42 else -42
				local degraus = peca(ex, y + visual.alturaAndar / 2, fz, 9.6, 0.4, 1, ferro, "Metal")
				table.insert(pecas, girada(degraus, 0, 0, inclina))
			end
		end
	end

	if quebrado then
		-- No lugar do telhado, paredes quebradas de alturas diferentes.
		for _, quina in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
			local alto = 2 + aleatorio() * 9
			local lado = 3 + aleatorio() * 7
			local borda = largura / 2 - 1
			local px, pz = x + quina[1] * (borda - lado / 2), z + quina[2] * borda
			table.insert(pecas, peca(px, piso + alto / 2, pz, lado, alto, 1.6, estilo.cor, estilo.material))
			table.insert(
				pecas,
				peca(
					x + quina[1] * borda,
					piso + alto / 3,
					z + quina[2] * (borda - lado / 2),
					1.6,
					alto / 1.5,
					lado,
					estilo.cor,
					estilo.material
				)
			)
		end
		table.insert(pecas, peca(x, piso + 0.2, z, largura - 3, 0.6, largura - 3, QUEIMADO, "Slate"))
		entulho(pecas, x, piso, z, largura * 0.33, 7, 7, aleatorio)
		local rombos = if predio.altura > 90 then 3 else 2
		for n = 1, rombos do
			buraco(pecas, predio, chao + predio.altura * (n - 0.3 + aleatorio() * 0.3) / rombos * 0.9, aleatorio)
		end
	else
		telhado(pecas, predio, estilo, piso, aleatorio)
	end
	if emChamas then
		table.insert(pecas, particulas(x, piso + 2, z, "Fogo"))
		table.insert(pecas, particulas(x, piso + 6, z, "Fumaca"))
	end
	return pecas
end

-- O monte que fica no lugar de um prédio que caiu.
function Decoracao.escombros(predio: Layout.Predio, config: any, visual: any): { Peca }
	local pecas: { Peca } = {}
	local aleatorio = sorteador(config, 5000 + predio.id)
	local estilo = Decoracao.estilo(predio, config, visual)
	local chao = predio.centro.y - predio.altura / 2
	local x, z = predio.centro.x, predio.centro.z
	local largura = predio.tamanho.x
	table.insert(pecas, peca(x, chao + 0.4, z, largura, 0.8, largura, { 58, 54, 52 }, "Slate"))
	entulho(pecas, x, chao, z, largura * 0.34, 14, 11, aleatorio)
	-- Pedaços de parede que ficaram em pé.
	for n = 1, 3 do
		local lado = if n % 2 == 0 then 1 else -1
		local alto = 6 + aleatorio() * 10
		local px = x + lado * largura * 0.36
		local pz = z + (aleatorio() - 0.5) * largura * 0.5
		local muro = peca(px, chao + alto / 2, pz, 1.4, alto, 6 + aleatorio() * 4, estilo.cor, estilo.material)
		table.insert(pecas, girada(muro, 0, 0, lado * (4 + aleatorio() * 8)))
	end
	return pecas
end

-- Um carro virado para qualquer lado. Destruído: queimado, às vezes de rodas para cima.
local function carro(
	pecas: { Peca },
	x: number,
	z: number,
	angulo: number,
	cor: Cor,
	destruido: boolean,
	capotado: boolean
)
	local a = math.rad(angulo)
	local function parte(
		comprido: number,
		alto: number,
		largo: number,
		y: number,
		frente: number,
		pintura: Cor,
		material: string?
	)
		local altura = if capotado then 4.6 - y else y
		local px, pz = x + math.cos(a) * frente, z - math.sin(a) * frente
		table.insert(pecas, girada(peca(px, altura, pz, comprido, alto, largo, pintura, material), 0, angulo, 0))
	end
	local lataria = if destruido then { 44, 36, 32 } else cor
	parte(11, 1.7, 5, 1.9, 0, lataria, if destruido then "CorrodedMetal" else "Metal")
	parte(6, 1.7, 4.4, 3.5, -0.6, if destruido then QUEIMADO else { 24, 28, 36 }, "Glass")
	parte(7.6, 1.6, 5.2, 0.8, 0, { 20, 20, 22 }, "Rubber")
	if destruido then
		return
	end
	parte(4.6, 0.3, 4.2, 4.4, -0.6, lataria, "Metal")
	parte(11.2, 0.5, 4, 2.1, 0, { 190, 176, 150 })
	if cor[1] > 220 and cor[3] < 60 then
		parte(1, 0.7, 2.4, 4.9, -0.6, { 240, 226, 180 }, "Neon")
	end
end

-- Faixas, árvores, postes, carros e estragos. Nada no meio dos cruzamentos, que são o lugar das torres.
function Decoracao.ruas(layout: Layout.LayoutCidade, config: any, visual: any): { Peca }
	local pecas: { Peca } = {}
	local aleatorio = sorteador(config, 0)
	local q, r = config.tamanhoQuarteirao, config.larguraRua
	local branco, amarelo = { 168, 168, 160 }, { 176, 142, 58 }

	-- Uma peça na rua: "ao longo" segue a rua, "de lado" é a distância do meio dela.
	local function naRua(emX: boolean, rua: number, aoLongo: number, deLado: number): (number, number)
		if emX then
			return aoLongo, rua + deLado
		end
		return rua + deLado, aoLongo
	end

	for _, emX in { true, false } do
		local ruas = if emX then config.quarteiroesZ else config.quarteiroesX
		local trechos = if emX then config.quarteiroesX else config.quarteiroesZ
		local comecoRua = -(if emX then layout.tamanhoTotal.z else layout.tamanhoTotal.x) / 2 + r / 2
		local comecoTrecho = -(if emX then layout.tamanhoTotal.x else layout.tamanhoTotal.z) / 2 + r + q / 2
		for n = 0, ruas do
			local rua = comecoRua + n * (q + r)
			for m = 0, trechos - 1 do
				local meio = comecoTrecho + m * (q + r)
				for tira = -2, 2 do
					local x, z = naRua(emX, rua, meio + tira * 12, 0)
					local tx, tz = if emX then 6 else 0.6, if emX then 0.6 else 6
					table.insert(pecas, peca(x, 0.05, z, tx, 0.1, tz, amarelo))
				end
				-- Faixa de pedestre nas duas pontas do trecho.
				for _, ponta in { -1, 1 } do
					for tira = -2, 2 do
						local x, z = naRua(emX, rua, meio + ponta * (q / 2 - 4), tira * 4.4)
						local tx, tz = if emX then 6 else 2, if emX then 2 else 6
						table.insert(pecas, peca(x, 0.05, z, tx, 0.1, tz, branco))
					end
				end
				-- Vagas dos dois lados da rua.
				for _, lado in { -1, 1 } do
					if aleatorio() < visual.chanceCarro then
						local destruido = aleatorio() < visual.chanceCarroDestruido
						-- Um carro destruído fica atravessado, mais para o meio da rua.
						local daGuia = if destruido then 5.5 else 3.5
						local x, z = naRua(emX, rua, meio + (aleatorio() - 0.5) * 36, lado * (r / 2 - daGuia))
						local torto = if destruido then (aleatorio() - 0.5) * 70 else (aleatorio() - 0.5) * 8
						local capotado = destruido and aleatorio() < 0.35
						local angulo = (if emX then 0 else 90) + torto
						carro(pecas, x, z, angulo, sortear(visual.coresCarro, aleatorio), destruido, capotado)
					end
				end
				if aleatorio() < visual.chanceCratera then
					local x, z = naRua(emX, rua, meio + (aleatorio() - 0.5) * 30, (aleatorio() - 0.5) * 4)
					table.insert(pecas, peca(x, 0.12, z, 15, 0.2, 15, { 44, 40, 38 }, "Slate", "Cylinder"))
					table.insert(pecas, peca(x, 0.2, z, 10, 0.2, 10, { 18, 17, 17 }, "Slate", "Cylinder"))
					for lasca = 1, 9 do
						local a = lasca / 9 * math.pi * 2 + aleatorio() * 0.4
						local px, pz = x + math.cos(a) * 6.4, z + math.sin(a) * 6.4
						local placa = peca(px, 0.6, pz, 1.4, 1.2 + aleatorio(), 3.6, { 58, 58, 60 }, "Asphalt")
						table.insert(pecas, girada(placa, 0, -math.deg(a), 38 + aleatorio() * 20))
					end
				elseif aleatorio() < visual.chanceEntulho then
					local lado = if aleatorio() < 0.5 then -1 else 1
					local x, z = naRua(emX, rua, meio + (aleatorio() - 0.5) * 44, lado * (r / 2 - 7))
					entulho(pecas, x, 0, z, 4.5, 6, 4, aleatorio)
				elseif aleatorio() < 0.15 then
					local x, z = naRua(emX, rua, meio, 4)
					table.insert(pecas, particulas(x, 0.5, z, "Vapor"))
				end
			end
		end
	end

	-- Calçadas: árvores quase sem folhas, postes e semáforos.
	for _, calcada in layout.calcadas do
		local cx, cz = calcada.centro.x, calcada.centro.z
		local y = config.alturaCalcada
		local borda = q / 2 - 1.6
		for _, d in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
			local x, z = cx + d[1] * borda, cz + d[2] * borda
			local alto = 7 + aleatorio() * 3
			table.insert(pecas, peca(x, y + alto / 2, z, 0.8, alto, 0.8, { 62, 50, 42 }, "Wood"))
			for galho = 1, 2 do
				local vira = aleatorio() * 180
				local ramo = peca(x, y + alto - 0.5, z, 0.4, 6, 0.4, { 62, 50, 42 }, "Wood")
				table.insert(pecas, girada(ramo, 0, vira, if galho == 1 then 40 else -40))
			end
			if aleatorio() < 0.4 then
				local copa = 4.5 + aleatorio() * 2
				local verde = sortear(visual.coresArvore, aleatorio)
				table.insert(pecas, peca(x, y + alto + 1, z, copa, copa, copa, verde, "LeafyGrass", "Ball"))
			end
		end
		for n, d in { { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } } do
			local x, z = cx + d[1] * borda, cz + d[2] * borda
			-- Só um dos quatro postes ainda ilumina.
			local acesa = n == 1
			local cor = if acesa then { 255, 206, 130 } else { 70, 70, 72 }
			local torto = if aleatorio() < 0.15 then 24 else 0
			table.insert(pecas, girada(peca(x, y + 7, z, 0.5, 14, 0.5, { 42, 44, 48 }, "Metal"), 0, 0, torto))
			if torto == 0 then
				local material = if acesa then "Neon" else "Glass"
				local luz = if acesa then 40 else nil
				table.insert(pecas, peca(x, y + 14.2, z, 1.8, 0.7, 1.8, cor, material, nil, luz))
			end
			if n == 2 then
				local caixa = { 36, 38, 36 }
				table.insert(pecas, peca(x - 3, y + 11, z, 6, 0.4, 0.4, { 42, 44, 48 }, "Metal"))
				table.insert(pecas, peca(x - 5.6, y + 9.6, z, 1, 2.8, 1, caixa, "Metal"))
				table.insert(pecas, peca(x - 5.6, y + 10.5, z, 0.7, 0.7, 1.3, { 255, 50, 40 }, "Neon"))
			end
		end
	end
	return pecas
end

-- Painéis luminosos nas fachadas perto do centro: { [id do prédio] = peça }.
function Decoracao.paineis(layout: Layout.LayoutCidade, config: any, visual: any): { [number]: Peca }
	local perto = table.clone(layout.predios)
	table.sort(perto, function(a, b)
		local da, db = a.centro.x ^ 2 + a.centro.z ^ 2, b.centro.x ^ 2 + b.centro.z ^ 2
		if math.abs(da - db) > 1 then
			return da < db
		end
		return a.id < b.id
	end)
	local paineis = {}
	for n = 1, math.min(visual.quantosPaineis, #perto) do
		local predio = perto[n]
		local anuncio = visual.paineis[(n - 1) % #visual.paineis + 1]
		-- De frente para a rua mais perto.
		local meioX = layout.calcadas[predio.quarteirao.i * config.quarteiroesZ + predio.quarteirao.j + 1].centro.x
		local meioZ = layout.calcadas[predio.quarteirao.i * config.quarteiroesZ + predio.quarteirao.j + 1].centro.z
		local fora = predio.tamanho.x / 2 + 1.8
		local y = config.alturaCalcada + math.min(predio.altura * 0.45, 34)
		local placa
		if n % 2 == 0 then
			local lado = if predio.centro.x > meioX then 1 else -1
			placa = peca(predio.centro.x + lado * fora, y, predio.centro.z, 24, 12, 1, anuncio.cor, "Neon")
			placa.giro = { x = 0, y = -90 * lado, z = 0 }
		else
			local lado = if predio.centro.z > meioZ then 1 else -1
			placa = peca(predio.centro.x, y, predio.centro.z + lado * fora, 24, 12, 1, anuncio.cor, "Neon")
			placa.giro = { x = 0, y = if lado == 1 then 180 else 0, z = 0 }
		end
		placa.texto = anuncio.texto
		paineis[predio.id] = placa
	end
	return paineis
end

-- Uma moldura quadrada em volta do meio do mapa, de "dentro" até "fora".
-- O miolo fica vazio: o que ninguém vê, embaixo da cidade, também custa para desenhar.
local function moldura(
	pecas: { Peca },
	dentro: number,
	fora: number,
	y: number,
	alto: number,
	cor: Cor,
	material: string,
	maior: number?
)
	local limite = maior or PECA_PERTO
	local comprido, fundo = fora + dentro, fora - dentro
	local partes, filas = math.ceil(comprido / limite), math.ceil(fundo / limite)
	local tl, tf = comprido / partes, fundo / filas
	for parte = 1, partes do
		for fila = 1, filas do
			local a, b = -fora + (parte - 0.5) * tl, dentro + (fila - 0.5) * tf
			-- Os quatro lados são o mesmo pedaço, virado.
			table.insert(pecas, peca(a, y, b, tl, alto, tf, cor, material))
			table.insert(pecas, peca(b, y, -a, tf, alto, tl, cor, material))
			table.insert(pecas, peca(-a, y, -b, tl, alto, tf, cor, material))
			table.insert(pecas, peca(-b, y, a, tf, alto, tl, cor, material))
		end
	end
end

-- Tudo o que fica fora do mapa: rio, margens, horizonte, ponte e a frota no céu.
function Decoracao.arredores(layout: Layout.LayoutCidade, config: any, visual: any): { Peca }
	local pecas: { Peca } = {}
	local aleatorio = sorteador(config, 9000)
	local meio = layout.tamanhoTotal.x / 2

	local margem = 500 -- onde começa o outro lado do rio
	local fundoDaMargem = 500
	-- O rio vai até sumir na névoa.
	moldura(pecas, meio + 6, margem * 3, -8, 2, visual.corAgua, "SmoothPlastic")
	moldura(pecas, margem * 3, visual.fimDaAgua, -8, 2, visual.corAgua, "SmoothPlastic", PECA_LONGE)
	-- A cidade fica em cima de uma margem de pedra, com píeres.
	moldura(pecas, meio - 6, meio + 12, -6, 9, { 78, 76, 74 }, "Concrete")
	for n = -3, 3 do
		for _, lado in { -1, 1 } do
			local z = n * 92 + 20
			table.insert(pecas, peca(lado * (meio + 45), -3.5, z, 70, 1.6, 16, { 84, 72, 62 }, "WoodPlanks"))
			if n % 2 == 0 then
				table.insert(pecas, peca(lado * (meio + 45), 2, z, 52, 9, 13, { 92, 70, 60 }, "CorrodedMetal"))
			end
		end
	end

	-- Do outro lado do rio.
	-- Perto o bastante para aparecer também com a qualidade gráfica baixa.
	moldura(pecas, margem, margem + fundoDaMargem, -5, 8, { 60, 60, 58 }, "Slate")
	for n = 1, visual.prediosNoHorizonte do
		local lado = n % 4
		local aoLongo = (aleatorio() * 2 - 1) * 640
		local fundo = margem + 30 + aleatorio() ^ 2 * 130
		local x = if lado == 0 then fundo elseif lado == 1 then -fundo else aoLongo
		local z = if lado == 2 then fundo elseif lado == 3 then -fundo else aoLongo
		local alto = 40 + aleatorio() ^ 2 * 190
		local largo = 34 + aleatorio() * 34
		local tom = 34 + math.floor(aleatorio() * 26)
		table.insert(pecas, peca(x, alto / 2 - 2, z, largo, alto, largo, { tom, tom, tom + 6 }, "Concrete"))
		if alto > 130 then
			table.insert(
				pecas,
				peca(x, alto + 10, z, largo * 0.55, 26, largo * 0.55, { tom, tom, tom + 6 }, "Concrete")
			)
		end
		-- Umas poucas janelas acesas do lado que olha para a cidade.
		for _ = 1, 3 do
			local solta, y = (aleatorio() - 0.5) * largo * 0.8, alto * (0.25 + aleatorio() * 0.65)
			local cor = visual.coresAcesas[1 + math.floor(aleatorio() * #visual.coresAcesas)]
			local frente = largo / 2 + 0.1
			if lado < 2 then
				local jx = if lado == 0 then x - frente else x + frente
				table.insert(pecas, peca(jx, y, z + solta, 0.6, 4, 3, cor, "Neon"))
			else
				local jz = if lado == 2 then z - frente else z + frente
				table.insert(pecas, peca(x + solta, y, jz, 3, 4, 0.6, cor, "Neon"))
			end
		end
		if n % 13 == 0 then
			table.insert(pecas, particulas(x, alto, z, "FumacaLonge"))
		end
	end

	-- Ponte pênsil até a outra margem, quebrada no meio.
	local pz = -(config.tamanhoQuarteirao + config.larguraRua)
	local aco = { 86, 84, 84 }
	local inicio, fim = meio + 10, margem + 10
	local vao = fim - inicio
	local t1, t2 = inicio + vao * 0.24, inicio + vao * 0.76
	table.insert(pecas, peca(inicio + vao * 0.22, 14, pz, vao * 0.44, 3, 26, { 62, 62, 64 }, "Asphalt"))
	table.insert(pecas, peca(fim - vao * 0.22, 14, pz, vao * 0.44, 3, 26, { 62, 62, 64 }, "Asphalt"))
	table.insert(pecas, girada(peca(inicio + vao * 0.47, 6, pz, 40, 3, 25, { 62, 62, 64 }, "Asphalt"), 0, 0, -28))
	-- Rampa de descida até a rua.
	table.insert(pecas, girada(peca(meio - 6, 7, pz, 46, 2, 22, { 62, 62, 64 }, "Asphalt"), 0, 0, 18))
	for _, tx in { t1, t2 } do
		for _, lado in { -1, 1 } do
			table.insert(pecas, peca(tx, 48, pz + lado * 13, 10, 110, 7, { 116, 102, 88 }, "Brick"))
		end
		table.insert(pecas, peca(tx, 98, pz, 10, 10, 32, { 116, 102, 88 }, "Brick"))
		table.insert(pecas, peca(tx, 32, pz, 9, 6, 20, { 116, 102, 88 }, "Brick"))
	end
	for _, lado in { -1, 1 } do
		-- Cada cabo desce das duas torres; pedaços retos fazem a curva.
		for _, trecho in { { t1, inicio }, { t1, t1 + vao * 0.18 }, { t2, fim }, { t2, t2 - vao * 0.18 } } do
			local antesX, antesY = trecho[1], 100
			for parte = 1, 5 do
				local t = parte / 5
				local x = trecho[1] + (trecho[2] - trecho[1]) * t
				local y = 100 - 82 * (1 - (1 - t) ^ 2)
				local dx, dy = x - antesX, y - antesY
				local comprimento = math.sqrt(dx * dx + dy * dy)
				local cabo =
					peca((x + antesX) / 2, (y + antesY) / 2, pz + lado * 13, comprimento, 1.2, 1.2, aco, "Metal")
				table.insert(pecas, girada(cabo, 0, 0, math.deg(math.atan2(dy, dx))))
				if y > 20 then
					table.insert(pecas, peca(x, (y + 15) / 2, pz + lado * 13, 0.6, y - 15, 0.6, aco, "Metal"))
				end
				antesX, antesY = x, y
			end
		end
	end

	-- A frota dos invasores, parada logo depois do rio.
	for _, nave in { { -450, 300, -330, 1 }, { 470, 330, 200, 0.8 }, { -240, 320, 500, 0.7 }, { 200, 340, -540, 0.9 } } do
		local x, y, z, t = nave[1], nave[2], nave[3], nave[4]
		local casco, claro = { 38, 40, 46 }, { 58, 60, 68 }
		table.insert(pecas, peca(x, y, z, 200 * t, 16 * t, 200 * t, casco, "Metal", "Cylinder"))
		table.insert(pecas, peca(x, y - 9 * t, z, 206 * t, 3 * t, 206 * t, { 255, 120, 30 }, "Neon", "Cylinder"))
		table.insert(pecas, peca(x, y - 18 * t, z, 140 * t, 18 * t, 140 * t, claro, "Metal", "Cylinder"))
		table.insert(pecas, peca(x, y - 28 * t, z, 40 * t, 4 * t, 40 * t, { 255, 140, 40 }, "Neon", "Cylinder"))
		table.insert(pecas, peca(x, y + 16 * t, z, 120 * t, 18 * t, 120 * t, claro, "Metal", "Cylinder"))
		for torre = 1, 4 do
			local a = torre / 4 * math.pi * 2 + 0.6
			local px, pz2 = x + math.cos(a) * 70 * t, z + math.sin(a) * 70 * t
			table.insert(pecas, peca(px, y + 28 * t, pz2, 14 * t, 44 * t, 14 * t, casco, "Metal"))
		end
	end
	return pecas
end

return Decoracao
