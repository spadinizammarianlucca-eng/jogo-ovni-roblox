local Classes = require("../src/shared/Config/Classes")
local Config = require("../src/shared/Config/Tecnologia")
local ConfigBatalha = require("../src/shared/Config/Batalha")
local ConfigVoo = require("../src/shared/Config/Voo")
local Equipes = require("../src/shared/Config/Equipes")
local Fisica = require("../src/shared/Voo/Fisica")
local Regras = require("../src/shared/Batalha/Tecnologia")
local RegrasBatalha = require("../src/shared/Batalha/Regras")
local RegrasClasses = require("../src/shared/Classes/Regras")

return function(esperar)
	local casos = {}

	casos["tecnologia: configuração padrão é válida, e a ruim é recusada"] = function()
		local ok, erro = Regras.validar(Config)
		esperar(ok, tostring(erro))
		for campo in Config do
			local c = table.clone(Config) :: any
			c[campo] = if campo == "niveis" then { 5, 5 } else 0
			esperar(not Regras.validar(c), `deveria recusar {campo}`)
		end
		local vazio = table.clone(Config) :: any
		vazio.niveis = {}
		esperar(not Regras.validar(vazio), "sem níveis")
	end

	casos["tecnologia: só uma equipe captura, e é a que defende"] = function()
		for _, equipe in Equipes do
			esperar(equipe.capturaPedacos == not equipe.atacaCidade, equipe.id)
		end
	end

	casos["tecnologia: o nível sobe no pedaço certo"] = function()
		esperar(Regras.nivel(Config, 0) == 0, "começa no zero")
		for n, precisa in Config.niveis do
			esperar(Regras.nivel(Config, precisa - 1) == n - 1, `antes do nível {n}`)
			esperar(Regras.nivel(Config, precisa) == n, `nível {n}`)
		end
		esperar(Regras.nivel(Config, 999) == #Config.niveis, "não passa do último")
	end

	casos["tecnologia: a barra enche até o próximo nível e recomeça"] = function()
		local c = { niveis = { 4, 10 } }
		esperar(Regras.progresso(c, 0) == 0, "vazia")
		esperar(Regras.progresso(c, 2) == 0.5, "metade")
		esperar(Regras.progresso(c, 4) == 0, "nível 1, vazia de novo")
		esperar(Regras.progresso(c, 7) == 0.5, "metade do nível 2")
		esperar(Regras.progresso(c, 50) == 1, "no último fica cheia")
	end

	casos["tecnologia: cada nível dá mais dano e vida"] = function()
		esperar(Regras.dano(Config, 0) == 1 and Regras.vidaMax(Config, 0, 110) == 110, "nível 0 não muda nada")
		for n = 1, #Config.niveis do
			esperar(Regras.dano(Config, n) > Regras.dano(Config, n - 1), "dano")
			esperar(Regras.vidaMax(Config, n, 110) > Regras.vidaMax(Config, n - 1, 110), "vida")
		end
		esperar(Regras.dano(Config, #Config.niveis) <= 1.5, "não pode ficar forte demais")
	end

	casos["tecnologia: a nave do computador passa perto do pedaço"] = function()
		local limites =
			Fisica.limitesDoVoo(ConfigVoo, { min = { x = -324, y = 0, z = -324 }, max = { x = 324, y = 350, z = 324 } })
		for _, classe in Classes do
			if not RegrasClasses.equipeDe(Equipes, classe).capturaPedacos then
				continue
			end
			local config = RegrasClasses.configDoVoo(ConfigVoo, classe)
			local pos, vel = { x = 0, y = 220, z = 0 }, { x = 0, y = 0, z = 60 }
			local alvo = { x = Config.alcanceRobo - 20, y = ConfigBatalha.robo.alturaMin, z = 0 }
			local perto = math.huge
			for _ = 1, 60 * 8 do
				local direcao = RegrasBatalha.pilotar(pos, alvo, 1, alvo.y, -40)
				vel = Fisica.passo(config, vel, pos, direcao, limites, 1 / 60)
				pos = { x = pos.x + vel.x / 60, y = pos.y + vel.y / 60, z = pos.z + vel.z / 60 }
				perto = math.min(perto, math.sqrt((pos.x - alvo.x) ^ 2 + (pos.y - alvo.y) ^ 2 + (pos.z - alvo.z) ^ 2))
			end
			esperar(perto <= Config.raioPegar, `{classe.id} só chegou a {perto} studs`)
		end
	end

	return casos
end
