local Config = require("../src/shared/Config/Cidade")
local ConfigDefesa = require("../src/shared/Config/Defesa")
local Decoracao = require("../src/shared/Cidade/Decoracao")
local Defesa = require("../src/shared/Defesa/Regras")
local Layout = require("../src/shared/Cidade/Layout")
local Visual = require("../src/shared/Config/Visual")

local function cabe(peca: any, x: number, z: number, meio: number): boolean
	-- Conta o giro da peça em pé (eixo Y).
	local giro = math.rad(if peca.giro then peca.giro.y else 0)
	local c, s = math.abs(math.cos(giro)), math.abs(math.sin(giro))
	local tx = (peca.tamanho.x * c + peca.tamanho.z * s) / 2
	local tz = (peca.tamanho.x * s + peca.tamanho.z * c) / 2
	return math.abs(peca.centro.x - x) + tx <= meio + 1e-6 and math.abs(peca.centro.z - z) + tz <= meio + 1e-6
end

return function(esperar)
	local casos = {}
	local layout = Layout.gerar(Config)
	local ruas = Decoracao.ruas(layout, Config, Visual)

	casos["visual: a configuração é válida"] = function()
		local ok, erro = Decoracao.validar(Visual)
		esperar(ok, tostring(erro))
	end

	casos["visual: a mesma cidade tem sempre os mesmos enfeites"] = function()
		for _, predio in layout.predios do
			local a = Decoracao.predio(predio, Config, Visual)
			local b = Decoracao.predio(predio, Config, Visual)
			esperar(#a == #b, `prédio {predio.id} mudou`)
			for n, peca in a do
				esperar(peca.centro.x == b[n].centro.x and peca.cor[1] == b[n].cor[1], `peça {n} mudou`)
			end
		end
	end

	casos["visual: os enfeites não saem do lote do prédio"] = function()
		local lote = Config.tamanhoQuarteirao / Config.lotesPorLado
		for _, predio in layout.predios do
			for n, peca in Decoracao.predio(predio, Config, Visual) do
				esperar(cabe(peca, predio.centro.x, predio.centro.z, lote / 2), `prédio {predio.id}, peça {n}`)
				esperar(peca.centro.y - peca.tamanho.y / 2 >= 0, `prédio {predio.id}, peça {n} no subsolo`)
			end
		end
	end

	casos["visual: todo prédio tem janelas, e aparecem os três estilos"] = function()
		local estilos, acesas = {}, 0
		for _, predio in layout.predios do
			estilos[Decoracao.estilo(predio, Config, Visual).nome] = true
			local vidros = 0
			for _, peca in Decoracao.predio(predio, Config, Visual) do
				if peca.cor == Visual.corVidro then
					vidros += 1
				elseif peca.material == "Neon" then
					acesas += 1
				end
			end
			esperar(vidros > 0, `prédio {predio.id} sem janelas`)
		end
		esperar(estilos.Tijolo and estilos.Concreto and estilos.Vidro, "faltou um estilo")
		esperar(acesas > 500, `só {acesas} janelas acesas`)
	end

	casos["visual: as torres ficam livres de enfeites"] = function()
		for _, torre in Defesa.posicoes(ConfigDefesa, Config) do
			for n, peca in ruas do
				local longe = math.abs(peca.centro.x - torre.x) - peca.tamanho.x / 2 >= 6
					or math.abs(peca.centro.z - torre.z) - peca.tamanho.z / 2 >= 6
				esperar(longe, `peça {n} em cima de uma torre`)
			end
		end
	end

	casos["visual: os enfeites da rua ficam dentro do mapa"] = function()
		for n, peca in ruas do
			esperar(cabe(peca, 0, 0, layout.tamanhoTotal.x / 2), `peça {n} fora do mapa`)
		end
	end

	casos["visual: a quantidade de peças e luzes tem limite"] = function()
		local pecas, luzes = #ruas, 0
		for _, peca in ruas do
			luzes += if peca.luz then 1 else 0
		end
		for _, predio in layout.predios do
			pecas += #Decoracao.predio(predio, Config, Visual)
		end
		print(`        {pecas} peças de enfeite, {luzes} luzes`)
		for _ in Decoracao.arredores(layout, Config, Visual) do
			pecas += 1
		end
		esperar(pecas <= 12000, `peças: {pecas}`)
		esperar(luzes <= 80, `luzes: {luzes}`)
	end

	casos["visual: os prédios quebrados e em chamas não passam do limite"] = function()
		local quebrados, fogos = 0, 0
		local chamas = Decoracao.emChamas(layout, Config, Visual)
		for _, predio in layout.predios do
			quebrados += if Decoracao.danificado(predio, Config, Visual) then 1 else 0
			if chamas[predio.id] then
				fogos += 1
				esperar(Decoracao.danificado(predio, Config, Visual), `prédio {predio.id} inteiro em chamas`)
			end
		end
		esperar(quebrados > 30 and quebrados < 80, `quebrados: {quebrados}`)
		esperar(fogos > 5 and fogos <= Visual.limiteFogos, `fogos: {fogos}`)
	end

	casos["visual: os escombros ficam no lote e são baixos"] = function()
		local lote = Config.tamanhoQuarteirao / Config.lotesPorLado
		for _, predio in layout.predios do
			for n, peca in Decoracao.escombros(predio, Config, Visual) do
				esperar(cabe(peca, predio.centro.x, predio.centro.z, lote / 2), `prédio {predio.id}, peça {n}`)
				esperar(
					peca.centro.y + peca.tamanho.y / 2 < Config.alturaMin + 4,
					`prédio {predio.id}, peça {n} alta`
				)
			end
		end
	end

	casos["visual: os painéis ficam no lote do prédio"] = function()
		local quantos = 0
		for id, painel in Decoracao.paineis(layout, Config, Visual) do
			local predio = layout.predios[id]
			local longe =
				math.max(math.abs(painel.centro.x - predio.centro.x), math.abs(painel.centro.z - predio.centro.z))
			esperar(longe + painel.tamanho.z / 2 <= Config.tamanhoQuarteirao / Config.lotesPorLado / 2, `painel {id}`)
			quantos += 1
		end
		esperar(quantos == Visual.quantosPaineis, `painéis: {quantos}`)
	end

	casos["visual: rio, horizonte e frota ficam fora da área de voo"] = function()
		local limite = layout.limites.max
		for n, peca in Decoracao.arredores(layout, Config, Visual) do
			local fora = math.abs(peca.centro.x) + peca.tamanho.x / 2 > limite.x
				or math.abs(peca.centro.z) + peca.tamanho.z / 2 > limite.z
				or peca.centro.y + peca.tamanho.y / 2 < 0
			esperar(fora, `peça {n} no meio do mapa`)
			esperar(math.max(peca.tamanho.x, peca.tamanho.y, peca.tamanho.z) <= 2048, `peça {n} grande demais`)
		end
	end

	return casos
end
