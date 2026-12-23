--!strict
-- Calcula os enfeites da cidade a partir do layout (M07).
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
}

export type Estilo = { nome: string, material: string, cor: Cor, alturaJanela: number, larguraColuna: number }

local Decoracao = {}

-- Quanto cada camada sai da parede. Camadas bem separadas não piscam de longe.
local SAI_VIDRO = 0.3
local SAI_ACESA = 0.6
local SAI_COLUNA = 1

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

local function escurecer(cor: Cor, quanto: number): Cor
	return { math.floor(cor[1] * quanto), math.floor(cor[2] * quanto), math.floor(cor[3] * quanto) }
end

-- Janelas e telhado de um prédio.
function Decoracao.predio(predio: Layout.Predio, config: any, visual: any): { Peca }
	local pecas: { Peca } = {}
	local estilo = Decoracao.estilo(predio, config, visual)
	local aleatorio = sorteador(config, 1000 + predio.id)
	local x, z = predio.centro.x, predio.centro.z
	local largura = predio.tamanho.x
	local chao = predio.centro.y - predio.altura / 2
	local topo = chao + predio.altura
	local vao = largura / visual.janelasPorLado

	-- Uma faixa de vidro por andar dá a volta no prédio, e as colunas a dividem em janelas.
	local andares = math.floor((predio.altura - 2) / visual.alturaAndar)
	for andar = 1, andares do
		local y = chao + (andar - 0.5) * visual.alturaAndar
		local vidro = largura + SAI_VIDRO * 2
		table.insert(pecas, peca(x, y, z, vidro, estilo.alturaJanela, vidro, visual.corVidro))
		-- Uma peça atravessa o prédio e acende a janela dos dois lados.
		for janela = 1, visual.janelasPorLado do
			local lado = (janela - 0.5) * vao - largura / 2
			local fundo = largura + SAI_ACESA * 2
			if aleatorio() < visual.chanceAcesa then
				local cor = sortear(visual.coresAcesas, aleatorio)
				table.insert(pecas, peca(x + lado, y, z, vao, estilo.alturaJanela, fundo, cor, "Neon"))
			end
			if aleatorio() < visual.chanceAcesa then
				local cor = sortear(visual.coresAcesas, aleatorio)
				table.insert(pecas, peca(x, y, z + lado, fundo, estilo.alturaJanela, vao, cor, "Neon"))
			end
		end
	end

	local fundo = largura + SAI_COLUNA * 2
	for coluna = 0, visual.janelasPorLado do
		-- As colunas das pontas ficam para dentro, para fechar a quina do prédio.
		local lado = math.clamp(
			coluna * vao - largura / 2,
			-largura / 2 + estilo.larguraColuna / 2,
			largura / 2 - estilo.larguraColuna / 2
		)
		local y = predio.centro.y
		table.insert(
			pecas,
			peca(x + lado, y, z, estilo.larguraColuna, predio.altura, fundo, estilo.cor, estilo.material)
		)
		table.insert(
			pecas,
			peca(x, y, z + lado, fundo, predio.altura, estilo.larguraColuna, estilo.cor, estilo.material)
		)
	end

	-- Telhado: uma beirada e as coisas em cima dela.
	local beirada = fundo + 1
	table.insert(pecas, peca(x, topo + 0.5, z, beirada, 1.5, beirada, escurecer(estilo.cor, 0.6), "Concrete"))
	local piso = topo + 1.25
	local cinza = { 120, 124, 132 }
	local cx = x + (aleatorio() - 0.5) * 14
	local cz = z + (aleatorio() - 0.5) * 14
	if predio.tipo == "Grande" then
		table.insert(pecas, peca(cx, piso + 3, cz, 12, 6, 12, cinza, "Metal"))
		table.insert(pecas, peca(cx, piso + 14, cz, 0.8, 16, 0.8, { 70, 72, 80 }, "Metal"))
		table.insert(pecas, peca(cx, piso + 22.5, cz, 2, 2, 2, { 255, 50, 40 }, "Neon", "Ball"))
	elseif aleatorio() < 0.5 then
		table.insert(pecas, peca(cx, piso + 2, cz, 5, 4, 5, { 74, 62, 56 }, "Wood"))
		table.insert(pecas, peca(cx, piso + 7.5, cz, 8, 7, 8, { 140, 98, 70 }, "Wood", "Cylinder"))
	else
		table.insert(pecas, peca(cx, piso + 1.5, cz, 7, 3, 5, cinza, "Metal"))
		table.insert(pecas, peca(x - (cx - x), piso + 1, z - (cz - z), 4, 2, 4, cinza, "Metal"))
	end
	return pecas
end

local function carro(pecas: { Peca }, x: number, z: number, emX: boolean, cor: Cor)
	local function parte(comprido: number, alto: number, largo: number, y: number, pintura: Cor, material: string?)
		local tx = if emX then comprido else largo
		local tz = if emX then largo else comprido
		table.insert(pecas, peca(x, y, z, tx, alto, tz, pintura, material))
	end
	parte(11, 2, 5, 1.8, cor)
	parte(6, 1.8, 4.4, 3.6, { 30, 36, 50 })
	parte(11.3, 0.6, 4, 2, { 255, 214, 150 }, "Neon")
	parte(8.6, 1.4, 5.3, 0.8, { 24, 24, 28 })
end

-- Faixas, árvores, postes e carros. Nada fica no meio dos cruzamentos, que são o lugar das torres.
function Decoracao.ruas(layout: Layout.LayoutCidade, config: any, visual: any): { Peca }
	local pecas: { Peca } = {}
	local aleatorio = sorteador(config, 0)
	local q, r = config.tamanhoQuarteirao, config.larguraRua
	local branco, amarelo = { 214, 214, 206 }, { 226, 178, 66 }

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
					local tx, tz = if emX then 6 else 0.8, if emX then 0.8 else 6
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
						local x, z = naRua(emX, rua, meio + (aleatorio() - 0.5) * 36, lado * (r / 2 - 3.5))
						carro(pecas, x, z, emX, sortear(visual.coresCarro, aleatorio))
					end
				end
			end
		end
	end

	-- Calçadas: uma árvore no meio de cada lado e um poste em cada quina.
	for _, calcada in layout.calcadas do
		local cx, cz = calcada.centro.x, calcada.centro.z
		local y = config.alturaCalcada
		local borda = q / 2 - 2
		for _, d in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
			local x, z = cx + d[1] * borda, cz + d[2] * borda
			local alto = 5 + aleatorio() * 2
			local copa = 7 + aleatorio() * 3
			table.insert(pecas, peca(x, y + alto / 2, z, 1, alto, 1, { 92, 66, 48 }, "Wood"))
			local verde = sortear(visual.coresArvore, aleatorio)
			table.insert(pecas, peca(x, y + alto + copa / 3, z, copa, copa, copa, verde, "Grass", "Ball"))
		end
		for _, d in { { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } } do
			local x, z = cx + d[1] * borda, cz + d[2] * borda
			-- Só dois dos quatro postes iluminam de verdade: luzes demais pesam.
			local luz = if d[1] == d[2] then 40 else nil
			table.insert(pecas, peca(x, y + 7, z, 0.6, 14, 0.6, { 52, 54, 62 }, "Metal"))
			table.insert(pecas, peca(x, y + 14.4, z, 2.2, 1.2, 2.2, { 255, 206, 130 }, "Neon", nil, luz))
		end
	end
	return pecas
end

return Decoracao
