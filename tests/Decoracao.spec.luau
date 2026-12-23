local Config = require("../src/shared/Config/Cidade")
local ConfigDefesa = require("../src/shared/Config/Defesa")
local Decoracao = require("../src/shared/Cidade/Decoracao")
local Defesa = require("../src/shared/Defesa/Regras")
local Layout = require("../src/shared/Cidade/Layout")
local Visual = require("../src/shared/Config/Visual")

local function cabe(peca: any, x: number, z: number, meio: number): boolean
	return math.abs(peca.centro.x - x) + peca.tamanho.x / 2 <= meio
		and math.abs(peca.centro.z - z) + peca.tamanho.z / 2 <= meio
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
		esperar(pecas <= 9000, `peças: {pecas}`)
		esperar(luzes <= 80, `luzes: {luzes}`)
	end

	return casos
end
