local Classes = require("../src/shared/Config/Classes")
local ConfigCidade = require("../src/shared/Config/Cidade")
local ConfigInvasao = require("../src/shared/Config/Invasao")
local Regras = require("../src/shared/Invasao/Regras")
local RegrasClasses = require("../src/shared/Classes/Regras")

local function tirosParaDerrubar(vida: number, dano: number): number
	local tiros, caiu = 0, false
	while not caiu do
		vida, caiu = Regras.danificar(vida, dano)
		tiros += 1
	end
	return tiros
end

return function(esperar)
	local casos = {}

	casos["invasão: configuração padrão é válida"] = function()
		local ok, erro = Regras.validar(ConfigInvasao)
		esperar(ok, tostring(erro))
	end

	casos["invasão: configuração ruim é recusada"] = function()
		for campo in ConfigInvasao do
			for _, ruim in { 0, -1, 0 / 0, math.huge, "3" } :: { any } do
				local c = table.clone(ConfigInvasao) :: any
				c[campo] = ruim
				esperar(not Regras.validar(c), `deveria recusar {campo} = {ruim}`)
			end
		end
	end

	casos["dano: tira vida, derruba uma vez só e nunca fica negativa"] = function()
		local vida, caiu = Regras.danificar(100, 30)
		esperar(vida == 70 and not caiu, "deveria sobrar 70")
		vida, caiu = Regras.danificar(20, 30)
		esperar(vida == 0 and caiu, "deveria cair")
		vida, caiu = Regras.danificar(0, 30)
		esperar(vida == 0 and not caiu, "não pode cair de novo")
	end

	casos["dano: prédio médio cai com 10 tiros do Recruta ou um laser"] = function()
		local recruta = RegrasClasses.porId(Classes, "Recruta")
		local medio = ConfigCidade.tipos[2]
		esperar(medio.nome == "Medio", "o segundo tipo deveria ser o Medio")
		esperar(tirosParaDerrubar(medio.vida, recruta.tiro.dano) == 10, "tiros")
		esperar(tirosParaDerrubar(medio.vida, recruta.poder.dano) == 1, "laser")
	end

	casos["rodada: espera, joga, mostra o placar e recomeça"] = function()
		local c = ConfigInvasao
		local function fase(atual, terminaEm, agora, temJogador, restantes)
			return Regras.proximaFase(atual, terminaEm, agora, temJogador, restantes, c)
		end
		esperar(fase("Esperando", 0, 10, false, 144) == nil, "sem jogador, continua esperando")

		local nova, fim = fase("Esperando", 0, 10, true, 144)
		esperar(nova == "Jogando" and fim == 10 + c.duracaoRodada, "deveria começar")
		esperar(fase("Jogando", fim, fim - 0.1, true, 5) == nil, "ainda não acabou")

		nova, fim = fase("Jogando", 100, 100, true, 5)
		esperar(nova == "Placar" and fim == 100 + c.duracaoPlacar, "o tempo acabou")
		nova = fase("Jogando", 100, 50, true, 0)
		esperar(nova == "Placar", "sem prédios, a rodada acaba antes")

		esperar(fase("Placar", 100, 99, true, 0) == nil, "o placar ainda aparece")
		nova = fase("Placar", 100, 100, true, 0)
		esperar(nova == "Jogando", "deveria recomeçar")
		nova = fase("Placar", 100, 100, false, 0)
		esperar(nova == "Esperando", "sem ninguém, espera")
	end

	casos["placar: mais pontos primeiro, empate sempre na mesma ordem"] = function()
		local lista = {
			{ nome = "Bia", pontos = 50, predios = 1 },
			{ nome = "Caio", pontos = 75, predios = 3 },
			{ nome = "Ana", pontos = 50, predios = 1 },
			{ nome = "Davi", pontos = 50, predios = 5 },
		}
		local ordem = {}
		for _, linha in Regras.ordenarPlacar(lista) do
			table.insert(ordem, linha.nome)
		end
		esperar(table.concat(ordem, " ") == "Caio Davi Ana Bia", table.concat(ordem, " "))
		esperar(lista[1].nome == "Bia", "não pode mudar a lista original")
	end

	casos["relógio: mostra minutos e segundos"] = function()
		for segundos, texto in { [180] = "3:00", [61.2] = "1:02", [9] = "0:09", [0] = "0:00", [-5] = "0:00" } do
			esperar(Regras.relogio(segundos) == texto, `{segundos} virou {Regras.relogio(segundos)}`)
		end
	end

	return casos
end
