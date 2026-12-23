--!strict
-- Gerador de layout da cidade (M01).
-- Módulo PURO: não usa APIs do Roblox, só tabelas e números.
-- Assim roda no jogo e também nos testes com Lune, fora do Studio.

export type Vetor = { x: number, y: number, z: number }

export type Bloco = {
	centro: Vetor,
	tamanho: Vetor,
}

export type Predio = {
	id: number,
	centro: Vetor,
	tamanho: Vetor,
	altura: number,
	tipo: string,
	vida: number,
	pontos: number,
	quarteirao: { i: number, j: number },
}

export type LayoutCidade = {
	tamanhoTotal: { x: number, z: number },
	chao: Bloco,
	calcadas: { Bloco },
	predios: { Predio },
	spawns: { Vetor },
	limites: { min: Vetor, max: Vetor },
}

local Layout = {}

local ESPESSURA_CHAO = 4

local function vetor(x: number, y: number, z: number): Vetor
	return { x = x, y = y, z = z }
end

-- Gerador pseudoaleatório determinístico (Park-Miller).
-- Não usamos Random.new para o resultado ser idêntico no Roblox e no Lune.
function Layout.novoAleatorio(semente: number): () -> number
	local estado = math.floor(semente) % 2147483647
	if estado <= 0 then
		estado = estado + 2147483646
	end
	return function(): number
		estado = (estado * 16807) % 2147483647
		return (estado - 1) / 2147483646
	end
end

function Layout.validarConfig(config: any): (boolean, string?)
	local positivos = {
		"quarteiroesX",
		"quarteiroesZ",
		"tamanhoQuarteirao",
		"larguraRua",
		"alturaCalcada",
		"lotesPorLado",
		"alturaMin",
		"alturaMax",
		"alturaLimiteVoo",
	}
	for _, campo in positivos do
		local valor = config[campo]
		if type(valor) ~= "number" or valor <= 0 then
			return false, `config.{campo} deve ser um número positivo`
		end
	end
	if config.alturaMin > config.alturaMax then
		return false, "config.alturaMin não pode ser maior que config.alturaMax"
	end
	if type(config.recuo) ~= "number" or config.recuo < 0 then
		return false, "config.recuo deve ser um número >= 0"
	end
	if config.recuo * 2 >= config.tamanhoQuarteirao / config.lotesPorLado then
		return false, "config.recuo é grande demais para o tamanho do lote"
	end
	if type(config.pesoCentro) ~= "number" or config.pesoCentro < 0 or config.pesoCentro > 1 then
		return false, "config.pesoCentro deve estar entre 0 e 1"
	end
	if type(config.tipos) ~= "table" or #config.tipos == 0 then
		return false, "config.tipos deve ter pelo menos um tipo"
	end
	if config.tipos[#config.tipos].alturaAte < config.alturaMax then
		return false, "o último tipo deve cobrir até config.alturaMax"
	end
	if type(config.spawns) ~= "table" or (config.spawns.quantidade or 0) < 1 then
		return false, "config.spawns.quantidade deve ser >= 1"
	end
	if config.spawns.altura <= config.alturaCalcada + config.alturaMax then
		return false, "config.spawns.altura deve ficar acima do prédio mais alto possível"
	end
	if config.spawns.altura >= config.alturaLimiteVoo then
		return false, "config.spawns.altura deve ficar abaixo de config.alturaLimiteVoo"
	end
	return true, nil
end

local function tipoPorAltura(config: any, altura: number): any
	for _, tipo in config.tipos do
		if altura <= tipo.alturaAte then
			return tipo
		end
	end
	return config.tipos[#config.tipos]
end

function Layout.gerar(config: any): LayoutCidade
	local ok, erro = Layout.validarConfig(config)
	if not ok then
		error(`Configuração da cidade inválida: {erro}`)
	end

	local aleatorio = Layout.novoAleatorio(config.semente or 1)
	local q = config.tamanhoQuarteirao
	local r = config.larguraRua
	local totalX = config.quarteiroesX * q + (config.quarteiroesX + 1) * r
	local totalZ = config.quarteiroesZ * q + (config.quarteiroesZ + 1) * r
	local metadeDiagonal = math.sqrt((totalX / 2) ^ 2 + (totalZ / 2) ^ 2)

	-- O chão inteiro é asfalto (as ruas); os quarteirões são calçadas elevadas.
	local layout: LayoutCidade = {
		tamanhoTotal = { x = totalX, z = totalZ },
		chao = {
			centro = vetor(0, -ESPESSURA_CHAO / 2, 0),
			tamanho = vetor(totalX, ESPESSURA_CHAO, totalZ),
		},
		calcadas = {},
		predios = {},
		spawns = {},
		limites = {
			min = vetor(-totalX / 2, 0, -totalZ / 2),
			max = vetor(totalX / 2, config.alturaLimiteVoo, totalZ / 2),
		},
	}

	local lote = q / config.lotesPorLado
	local base = lote - 2 * config.recuo
	local id = 0

	for i = 0, config.quarteiroesX - 1 do
		for j = 0, config.quarteiroesZ - 1 do
			local inicioX = -totalX / 2 + r + i * (q + r)
			local inicioZ = -totalZ / 2 + r + j * (q + r)

			table.insert(layout.calcadas, {
				centro = vetor(inicioX + q / 2, config.alturaCalcada / 2, inicioZ + q / 2),
				tamanho = vetor(q, config.alturaCalcada, q),
			})

			for a = 0, config.lotesPorLado - 1 do
				for b = 0, config.lotesPorLado - 1 do
					local cx = inicioX + (a + 0.5) * lote
					local cz = inicioZ + (b + 0.5) * lote

					-- Prédios perto do centro tendem a ser mais altos.
					local distancia = math.sqrt(cx * cx + cz * cz) / metadeDiagonal
					local t = (1 - config.pesoCentro) * aleatorio() + config.pesoCentro * (1 - distancia)
					t = math.clamp(t, 0, 1)
					local altura = math.floor(config.alturaMin + (config.alturaMax - config.alturaMin) * t + 0.5)
					local tipo = tipoPorAltura(config, altura)

					id += 1
					table.insert(layout.predios, {
						id = id,
						centro = vetor(cx, config.alturaCalcada + altura / 2, cz),
						tamanho = vetor(base, altura, base),
						altura = altura,
						tipo = tipo.nome,
						vida = tipo.vida,
						pontos = tipo.pontos,
						quarteirao = { i = i, j = j },
					})
				end
			end
		end
	end

	-- Spawns em círculo sobre a cidade.
	local raio = math.min(totalX, totalZ) / 4
	for n = 1, config.spawns.quantidade do
		local angulo = (n - 1) / config.spawns.quantidade * 2 * math.pi
		table.insert(layout.spawns, vetor(raio * math.cos(angulo), config.spawns.altura, raio * math.sin(angulo)))
	end

	return layout
end

-- O nome da parte de um prédio no Workspace. O cliente usa para achar os enfeites dele.
function Layout.nomeDoPredio(id: number): string
	return string.format("Predio_%03d", id)
end

-- Quantas partes o Construtor cria: chão + calçadas + prédios + spawns.
function Layout.contarPartes(layout: LayoutCidade): number
	return 1 + #layout.calcadas + #layout.predios + #layout.spawns
end

return Layout
