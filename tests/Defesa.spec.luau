local ConfigCidade = require("../src/shared/Config/Cidade")
local ConfigDefesa = require("../src/shared/Config/Defesa")
local ConfigInvasao = require("../src/shared/Config/Invasao")
local Layout = require("../src/shared/Cidade/Layout")
local Regras = require("../src/shared/Defesa/Regras")

local function v(x: number, y: number, z: number)
	return { x = x, y = y, z = z }
end

return function(esperar)
	local casos = {}

	casos["defesa: configuração padrão é válida"] = function()
		local ok, erro = Regras.validar(ConfigDefesa)
		esperar(ok, tostring(erro))
		local ultimo = ConfigDefesa.niveis[#ConfigDefesa.niveis]
		esperar(ultimo.desde < ConfigInvasao.duracaoRodada, "o último nível precisa caber na rodada")
	end

	casos["defesa: configuração ruim é recusada"] = function()
		local function recusa(nome: string, estragar)
			local c = table.clone(ConfigDefesa) :: any
			c.niveis = {}
			for n, nivel in ConfigDefesa.niveis do
				c.niveis[n] = table.clone(nivel)
			end
			estragar(c)
			esperar(not Regras.validar(c), `deveria recusar: {nome}`)
		end
		recusa("dano zero", function(c)
			c.dano = 0
		end)
		recusa("alcance NaN", function(c)
			c.alcance = 0 / 0
		end)
		recusa("sem níveis", function(c)
			c.niveis = {}
		end)
		recusa("níveis fora de ordem", function(c)
			c.niveis[2].desde = 0
		end)
		recusa("mais torres do que lugares", function(c)
			c.niveis[3].torres = #c.cruzamentos + 1
		end)
		recusa("menos torres depois", function(c)
			c.niveis[3].torres = 1
		end)
	end

	casos["defesa: fica mais difícil a cada minuto"] = function()
		for tempo, certo in { [0] = 1, [59.9] = 1, [60] = 2, [119.9] = 2, [120] = 3, [500] = 3 } do
			esperar(Regras.nivel(ConfigDefesa, tempo) == certo, `aos {tempo}s deveria ser o nível {certo}`)
		end
		for n = 2, #ConfigDefesa.niveis do
			local antes, depois = ConfigDefesa.niveis[n - 1], ConfigDefesa.niveis[n]
			esperar(depois.torres > antes.torres and depois.intervalo < antes.intervalo, `nível {n}`)
		end
	end

	casos["defesa: as torres ficam na rua, longe dos prédios e em lugares diferentes"] = function()
		local layout = Layout.gerar(ConfigCidade)
		local posicoes = Regras.posicoes(ConfigDefesa, ConfigCidade)
		esperar(#posicoes == #ConfigDefesa.cruzamentos, "quantidade")
		local vistos = {}
		for _, p in posicoes do
			local chave = `{p.x},{p.z}`
			esperar(not vistos[chave], `duas torres em {chave}`)
			vistos[chave] = true
			esperar(math.abs(p.x) < layout.limites.max.x and math.abs(p.z) < layout.limites.max.z, "fora do mapa")
			for _, predio in layout.predios do
				local folgaX = math.abs(p.x - predio.centro.x) - predio.tamanho.x / 2
				local folgaZ = math.abs(p.z - predio.centro.z) - predio.tamanho.z / 2
				esperar(math.max(folgaX, folgaZ) >= 14, `torre em {chave} perto demais do prédio {predio.id}`)
			end
		end
	end

	casos["mira da torre: acerta quem voa reto"] = function()
		local origem, s = v(0, 70, 0), ConfigDefesa.velocidadeTiro
		for _, vel in { v(0, 0, 0), v(80, 0, 0), v(0, 45, -55), v(-110, 0, 0), v(60, -40, 60) } do
			local alvo = v(100, 150, -80)
			local d = Regras.mirar(origem, alvo, vel, s)
			esperar(math.abs(d.x ^ 2 + d.y ^ 2 + d.z ^ 2 - 1) < 1e-6, "a direção deveria ter tamanho 1")
			local menor = math.huge
			for passo = 0, 600 do
				local t = passo / 60
				local x = origem.x + d.x * s * t - alvo.x - vel.x * t
				local y = origem.y + d.y * s * t - alvo.y - vel.y * t
				local z = origem.z + d.z * s * t - alvo.z - vel.z * t
				menor = math.min(menor, math.sqrt(x * x + y * y + z * z))
			end
			esperar(menor < 3, `passou a {menor} studs`)
		end
	end

	casos["mira da torre: dá para desviar mudando de direção"] = function()
		local origem, alvo, s = v(0, 70, 0), v(120, 150, 0), ConfigDefesa.velocidadeTiro
		local d = Regras.mirar(origem, alvo, v(0, 0, 55), s)
		local menor = math.huge
		for passo = 0, 300 do
			local t = passo / 60
			-- O OVNI mais lento vira para o outro lado logo depois do disparo.
			local z = if t < 0.2 then 55 * t else 11 - 55 * (t - 0.2)
			local p = v(origem.x + d.x * s * t, origem.y + d.y * s * t, origem.z + d.z * s * t)
			menor = math.min(menor, math.sqrt((p.x - alvo.x) ^ 2 + (p.y - alvo.y) ^ 2 + (p.z - z) ^ 2))
		end
		esperar(menor > ConfigDefesa.raioAcerto, `deveria errar, passou a {menor}`)
	end

	casos["mira da torre: alvo rápido demais não dá erro"] = function()
		local d = Regras.mirar(v(0, 0, 0), v(100, 0, 0), v(900, 0, 0), 150)
		esperar(d.x == 1 and d.y == 0 and d.z == 0, "deveria mirar direto")
		d = Regras.mirar(v(0, 0, 0), v(0, 0, 0), v(0, 0, 0), 150)
		esperar(d.x == d.x, "não pode dar NaN")
	end

	casos["tiro da torre: percebe o acerto no meio do passo"] = function()
		local a, b = v(0, 0, 0), v(100, 0, 0)
		esperar(Regras.acertou(a, b, v(50, 6, 0), 7), "passou do lado")
		esperar(not Regras.acertou(a, b, v(50, 8, 0), 7), "passou longe")
		esperar(not Regras.acertou(a, b, v(-8, 0, 0), 7), "atrás")
		esperar(Regras.acertou(a, a, v(3, 0, 0), 7), "parado")
	end

	casos["vida: só recupera depois de um tempo sem levar tiro"] = function()
		local c = ConfigDefesa
		esperar(Regras.recuperar(50, 100, c.esperaRecuperar - 0.1, 1, c) == 50, "cedo demais")
		esperar(Regras.recuperar(50, 100, c.esperaRecuperar, 1, c) == 60, "deveria recuperar 10")
		esperar(Regras.recuperar(95, 100, 99, 1, c) == 100, "não passa do máximo")
		esperar(Regras.recuperar(0, 100, 99, 1, c) == 0, "destruído não recupera")
	end

	casos["estrago: só aparece com pouca vida e some quando explode"] = function()
		esperar(Regras.estrago(100, 100, 0.5) == 0, "inteiro")
		esperar(Regras.estrago(50, 100, 0.5) == 0, "no limite")
		esperar(math.abs(Regras.estrago(25, 100, 0.5) - 0.5) < 1e-9, "metade do limite")
		esperar(Regras.estrago(1, 100, 0.5) > 0.9, "quase sem vida")
		esperar(Regras.estrago(0, 100, 0.5) == 0, "explodiu")
		esperar(Regras.estrago(10, 0, 0.5) == 0, "sem vida máxima")
	end

	return casos
end
