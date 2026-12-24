local Classes = require("../src/shared/Config/Classes")
local ConfigBatalha = require("../src/shared/Config/Batalha")
local ConfigCidade = require("../src/shared/Config/Cidade")
local ConfigVoo = require("../src/shared/Config/Voo")
local Equipes = require("../src/shared/Config/Equipes")
local Fisica = require("../src/shared/Voo/Fisica")
local Regras = require("../src/shared/Batalha/Regras")
local RegrasClasses = require("../src/shared/Classes/Regras")

local function v(x, y, z)
	return { x = x, y = y, z = z }
end

return function(esperar)
	local casos = {}

	casos["batalha: configuração padrão é válida"] = function()
		local ok, erro = Regras.validar(ConfigBatalha)
		esperar(ok, tostring(erro))
		esperar(ConfigBatalha.robo.alturaMin > ConfigCidade.alturaMax + 10, "os robôs poderiam bater nos prédios")
		esperar(ConfigBatalha.robo.alturaMax < ConfigCidade.alturaLimiteVoo, "os robôs passariam do teto")
	end

	casos["batalha: configuração ruim é recusada"] = function()
		for campo in ConfigBatalha do
			local c = table.clone(ConfigBatalha) :: any
			c[campo] = if campo == "robo" then { dano = -1 } else 0
			esperar(not Regras.validar(c), `deveria recusar {campo}`)
		end
	end

	casos["batalha: o tiro pega a primeira nave do caminho"] = function()
		local naves = { v(0, 0, 200), v(5, 0, 100), v(0, 0, -50), v(40, 0, 60) }
		local n, distancia = Regras.primeiraNoCaminho(v(0, 0, 0), v(0, 0, 1), 500, naves, 9)
		esperar(n == 2 and math.abs(distancia - 100) < 1e-6, `pegou {n}`)
		esperar(Regras.primeiraNoCaminho(v(0, 0, 0), v(0, 0, 1), 80, naves, 9) == nil, "longe demais")
		esperar(Regras.primeiraNoCaminho(v(0, 0, 0), v(0, 1, 0), 500, naves, 9) == nil, "para o outro lado")
		esperar(Regras.primeiraNoCaminho(v(0, 0, 0), v(0, 0, 1), 500, {}, 9) == nil, "sem naves")
	end

	casos["batalha: a ajuda da mira cresce com a distância"] = function()
		local naves = { v(14, 0, 300) }
		esperar(Regras.primeiraNoCaminho(v(0, 0, 0), v(0, 0, 1), 500, naves, 9) == nil, "sem ajuda, erra")
		esperar(Regras.primeiraNoCaminho(v(0, 0, 0), v(0, 0, 1), 500, naves, 9, 0.03) == 1, "com ajuda, acerta")
	end

	casos["batalha: nenhum poder derruba com um golpe só uma nave com vida cheia"] = function()
		for _, atira in Classes do
			for _, leva in Classes do
				local dano = Regras.danoDoPoder(ConfigBatalha, atira.poder.dano or 0, leva.vida)
				esperar(dano <= leva.vida / 2, `{atira.id} tira {dano} de {leva.id}`)
			end
		end
		esperar(Regras.danoDoPoder(ConfigBatalha, 250, 280) == 75, "laser do Recruta na Nave-Mãe")
	end

	casos["batalha: nave com mais vida vale mais pontos"] = function()
		esperar(Regras.pontosDaNave(ConfigBatalha, 100) == 40, "Recruta")
		esperar(Regras.pontosDaNave(ConfigBatalha, 280) == 110, "Nave-Mãe")
		esperar(Regras.pontosDaNave(ConfigBatalha, 1) == 5, "o mínimo é 5")
	end

	casos["batalha: proteger a cidade rende menos quando prédios caem"] = function()
		esperar(Regras.pontosDaProtecao(ConfigBatalha, 144, 144) == ConfigBatalha.pontosProtecao, "inteira")
		esperar(Regras.pontosDaProtecao(ConfigBatalha, 0, 144) == 0, "destruída")
		esperar(Regras.pontosDaProtecao(ConfigBatalha, 0, 0) == 0, "sem cidade")
	end

	casos["batalha: naves do computador completam as equipes"] = function()
		local n, max = ConfigBatalha.navesPorEquipe, ConfigBatalha.maxNavesPorEquipe
		esperar(Regras.robos(ConfigBatalha, 1, 0) == n - 1, "um jogador ocupa uma vaga")
		esperar(Regras.robos(ConfigBatalha, 0, 1) == n, "a outra equipe fica completa")
		esperar(Regras.robos(ConfigBatalha, 0, 5) == 5, "cinco jogadores enfrentam cinco")
		esperar(Regras.robos(ConfigBatalha, 0, 30) == max, "tem um limite")
		esperar(Regras.robos(ConfigBatalha, 9, 9) == 0, "só jogadores")
	end

	casos["batalha: quem vence a rodada"] = function()
		local function vence(invasores, terra, predios)
			return Regras.vencedor(Equipes, { Invasores = invasores, Terra = terra }, predios)
		end
		esperar(vence(10, 5, 9) == "Invasores", "mais pontos")
		esperar(vence(5, 10, 9) == "Terra", "mais pontos")
		esperar(vence(7, 7, 9) == nil, "empate")
		esperar(vence(5, 10, 0) == "Invasores", "a cidade inteira caiu")
	end

	casos["batalha: o piloto chega perto do alvo, não para em cima dele e não sai da altura"] = function()
		local r = ConfigBatalha.robo
		local limites = Fisica.limitesDoVoo(ConfigVoo, { min = v(-324, 0, -324), max = v(324, 350, 324) })
		for _, classe in Classes do
			local config = RegrasClasses.configDoVoo(ConfigVoo, classe)
			local pos, vel, alvo = v(-230, 230, 0), v(0, 0, 0), v(120, 60, 80)
			local perto, somada, conta = math.huge, 0, 0
			for passo = 1, 60 * 30 do
				local direcao = Regras.pilotar(pos, alvo, 1, r.alturaMin, r.distancia)
				vel = Fisica.passo(config, vel, pos, direcao, limites, 1 / 60)
				pos = v(pos.x + vel.x / 60, pos.y + vel.y / 60, pos.z + vel.z / 60)
				esperar(pos.y > ConfigCidade.alturaMax + 5, `{classe.id} desceu até {pos.y}`)
				if passo > 60 * 15 then
					local d = math.sqrt((alvo.x - pos.x) ^ 2 + (alvo.z - pos.z) ^ 2)
					perto = math.min(perto, d)
					somada += d
					conta += 1
				end
			end
			local media = somada / conta
			esperar(media > 50 and media < 170, `{classe.id} ficou a {media} studs do alvo`)
			esperar(perto > 20, `{classe.id} passou por cima do alvo`)
		end
	end

	return casos
end
