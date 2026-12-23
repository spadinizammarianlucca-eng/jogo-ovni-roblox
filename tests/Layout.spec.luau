local Layout = require("../src/shared/Cidade/Layout")
local Config = require("../src/shared/Config/Cidade")

local function copiar(t: any): any
	if type(t) ~= "table" then
		return t
	end
	local c = {}
	for k, v in t do
		c[k] = copiar(v)
	end
	return c
end

local function sobrepoe(a: any, b: any): boolean
	return math.abs(a.centro.x - b.centro.x) < (a.tamanho.x + b.tamanho.x) / 2
		and math.abs(a.centro.z - b.centro.z) < (a.tamanho.z + b.tamanho.z) / 2
end

return function(esperar)
	local casos = {}
	local layout = Layout.gerar(Config)

	casos["config padrão é válida"] = function()
		local ok, erro = Layout.validarConfig(Config)
		esperar(ok, tostring(erro))
	end

	casos["mesma semente gera a mesma cidade"] = function()
		local outro = Layout.gerar(Config)
		for n, predio in layout.predios do
			esperar(predio.altura == outro.predios[n].altura, `altura diferente no prédio {n}`)
		end
	end

	casos["semente diferente gera alturas diferentes"] = function()
		local c = copiar(Config)
		c.semente = Config.semente + 1
		local outro = Layout.gerar(c)
		local diferentes = 0
		for n, predio in layout.predios do
			if predio.altura ~= outro.predios[n].altura then
				diferentes += 1
			end
		end
		esperar(diferentes > 0, "nenhuma altura mudou")
	end

	casos["quantidade de quarteirões e prédios"] = function()
		local q = Config.quarteiroesX * Config.quarteiroesZ
		esperar(#layout.calcadas == q, `calçadas: {#layout.calcadas}, esperado {q}`)
		local p = q * Config.lotesPorLado ^ 2
		esperar(#layout.predios == p, `prédios: {#layout.predios}, esperado {p}`)
	end

	casos["alturas dentro do intervalo"] = function()
		for _, predio in layout.predios do
			esperar(
				predio.altura >= Config.alturaMin and predio.altura <= Config.alturaMax,
				`prédio {predio.id} com altura {predio.altura}`
			)
		end
	end

	casos["prédios apoiados na calçada"] = function()
		for _, predio in layout.predios do
			local baseY = predio.centro.y - predio.tamanho.y / 2
			esperar(math.abs(baseY - Config.alturaCalcada) < 1e-6, `prédio {predio.id} com base em y={baseY}`)
		end
	end

	casos["prédios não se sobrepõem"] = function()
		for a = 1, #layout.predios do
			for b = a + 1, #layout.predios do
				esperar(not sobrepoe(layout.predios[a], layout.predios[b]), `prédios {a} e {b} se sobrepõem`)
			end
		end
	end

	casos["prédios ficam dentro do seu quarteirão (fora das ruas)"] = function()
		for _, predio in layout.predios do
			local i, j = predio.quarteirao.i, predio.quarteirao.j
			local calcada = layout.calcadas[i * Config.quarteiroesZ + j + 1]
			esperar(
				math.abs(predio.centro.x - calcada.centro.x) + predio.tamanho.x / 2 <= calcada.tamanho.x / 2
					and math.abs(predio.centro.z - calcada.centro.z) + predio.tamanho.z / 2 <= calcada.tamanho.z / 2,
				`prédio {predio.id} sai do quarteirão`
			)
		end
	end

	casos["tudo dentro dos limites do mapa"] = function()
		local min, max = layout.limites.min, layout.limites.max
		for _, predio in layout.predios do
			esperar(predio.centro.x - predio.tamanho.x / 2 >= min.x, `prédio {predio.id} fora em x-`)
			esperar(predio.centro.x + predio.tamanho.x / 2 <= max.x, `prédio {predio.id} fora em x+`)
			esperar(predio.centro.z - predio.tamanho.z / 2 >= min.z, `prédio {predio.id} fora em z-`)
			esperar(predio.centro.z + predio.tamanho.z / 2 <= max.z, `prédio {predio.id} fora em z+`)
		end
	end

	casos["prédios mais altos perto do centro (média)"] = function()
		local somaCentro, nCentro, somaBorda, nBorda = 0, 0, 0, 0
		local raio = layout.tamanhoTotal.x / 4
		for _, predio in layout.predios do
			local d = math.sqrt(predio.centro.x ^ 2 + predio.centro.z ^ 2)
			if d < raio then
				somaCentro += predio.altura
				nCentro += 1
			else
				somaBorda += predio.altura
				nBorda += 1
			end
		end
		esperar(nCentro > 0 and nBorda > 0, "faltam prédios no centro ou na borda")
		esperar(somaCentro / nCentro > somaBorda / nBorda, "centro não é mais alto que a borda")
	end

	casos["tipo, vida e pontos coerentes com a altura"] = function()
		for _, predio in layout.predios do
			local esperado
			for _, tipo in Config.tipos do
				if predio.altura <= tipo.alturaAte then
					esperado = tipo
					break
				end
			end
			esperar(predio.tipo == esperado.nome, `prédio {predio.id}: tipo {predio.tipo}, esperado {esperado.nome}`)
			esperar(predio.vida == esperado.vida and predio.pontos == esperado.pontos, `prédio {predio.id}: valores`)
		end
	end

	casos["spawns acima dos prédios e dentro dos limites"] = function()
		esperar(#layout.spawns == Config.spawns.quantidade, "quantidade de spawns")
		local maisAlto = 0
		for _, predio in layout.predios do
			maisAlto = math.max(maisAlto, predio.centro.y + predio.tamanho.y / 2)
		end
		for n, s in layout.spawns do
			esperar(s.y > maisAlto, `spawn {n} abaixo do prédio mais alto`)
			esperar(s.y < layout.limites.max.y, `spawn {n} acima do teto`)
			esperar(math.abs(s.x) <= layout.limites.max.x and math.abs(s.z) <= layout.limites.max.z, `spawn {n} fora`)
		end
	end

	casos["contagem de partes dentro do orçamento (500)"] = function()
		local partes = Layout.contarPartes(layout)
		print(`        partes: {partes}, tamanho: {layout.tamanhoTotal.x}x{layout.tamanhoTotal.z} studs`)
		esperar(partes <= 500, `partes: {partes}`)
	end

	casos["config inválida é rejeitada"] = function()
		local ruins = {
			function(c)
				c.alturaMin = c.alturaMax + 1
			end,
			function(c)
				c.recuo = c.tamanhoQuarteirao
			end,
			function(c)
				c.quarteiroesX = 0
			end,
			function(c)
				c.pesoCentro = 2
			end,
			function(c)
				c.spawns.altura = 1
			end,
		}
		for n, estragar in ruins do
			local c = copiar(Config)
			estragar(c)
			local ok = Layout.validarConfig(c)
			esperar(not ok, `config ruim {n} foi aceita`)
			esperar(not pcall(Layout.gerar, c), `gerar aceitou config ruim {n}`)
		end
	end

	casos["gerador aleatório fica em [0, 1)"] = function()
		local aleatorio = Layout.novoAleatorio(42)
		for _ = 1, 10000 do
			local x = aleatorio()
			esperar(x >= 0 and x < 1, `valor {x}`)
		end
	end

	return casos
end
