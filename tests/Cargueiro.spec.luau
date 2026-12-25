local Classes = require("../src/shared/Config/Classes")
local Config = require("../src/shared/Config/Cargueiro")
local ConfigInvasao = require("../src/shared/Config/Invasao")
local Equipes = require("../src/shared/Config/Equipes")
local Regras = require("../src/shared/Batalha/Cargueiro")
local RegrasClasses = require("../src/shared/Classes/Regras")

return function(esperar)
	local casos = {}

	casos["cargueiro: configuração padrão é válida, e a ruim é recusada"] = function()
		local ok, erro = Regras.validar(Config)
		esperar(ok, tostring(erro))
		for campo, valor in Config do
			if type(valor) == "number" then
				local c = table.clone(Config) :: any
				c[campo] = 0
				esperar(not Regras.validar(c), `deveria recusar {campo}`)
			end
		end
		local muitas = table.clone(Config) :: any
		muitas.enxame = table.clone(Config.enxame)
		muitas.enxame.quantidade = 200
		esperar(not Regras.validar(muitas), "enxame que não consegue sair")
		local semFase = table.clone(Config) :: any
		semFase.fases = { Config.fases[1] }
		esperar(not Regras.validar(semFase), "sem fases")
	end

	casos["cargueiro: usa três canhões e classes dos invasores"] = function()
		esperar(#Config.canhoes == 3, "três canhões")
		for _, id in { Config.classe, Config.enxame.classe } do
			local classe = RegrasClasses.porId(Classes, id)
			esperar(classe ~= nil and RegrasClasses.equipeDe(Equipes, classe).atacaCidade, id)
		end
	end

	casos["cargueiro: só vem com os invasores perdendo e com tempo"] = function()
		local passou, falta = Config.esperaInicial, Regras.duracao(Config) + Config.sobraDepois
		esperar(passou + falta <= ConfigInvasao.duracaoRodada, "cabe numa rodada")
		esperar(Regras.deveVir(Config, Config.diferenca, passou, falta, 0, 0), "perdendo e com tempo")
		esperar(not Regras.deveVir(Config, Config.diferenca - 1, passou, falta, 0, 0), "quase empatado")
		esperar(not Regras.deveVir(Config, -500, passou, falta, 0, 0), "ganhando")
		esperar(not Regras.deveVir(Config, 500, passou - 1, falta, 0, 0), "cedo demais")
		esperar(not Regras.deveVir(Config, 500, passou, falta - 1, 0, 0), "tarde demais")
	end

	casos["cargueiro: volta depois do descanso, até o limite da rodada"] = function()
		local dura, descanso = Regras.duracao(Config), Config.intervalo
		local todas = Config.vezes * dura + (Config.vezes - 1) * descanso
		esperar(
			Config.esperaInicial + todas + Config.sobraDepois <= ConfigInvasao.duracaoRodada,
			"todas as vezes cabem numa rodada"
		)
		esperar(Regras.deveVir(Config, 500, 90, 90, 1, descanso), "descansou")
		esperar(not Regras.deveVir(Config, 500, 90, 90, 1, descanso - 1), "ainda descansando")
		esperar(not Regras.deveVir(Config, 500, 90, 90, Config.vezes, 999), "já veio todas as vezes")
	end

	casos["cargueiro: passa pelas fases em ordem e vai embora"] = function()
		local idade = 0
		for _, fase in Config.fases do
			local nome, t = Regras.fase(Config, idade)
			esperar(nome == fase.nome and t == 0, `começo de {fase.nome}`)
			nome = Regras.fase(Config, idade + fase.segundos - 0.01)
			esperar(nome == fase.nome, `fim de {fase.nome}`)
			idade += fase.segundos
		end
		esperar(Regras.fase(Config, idade) == nil, "foi embora")
	end

	casos["cargueiro: o enxame inteiro sai com o portão aberto"] = function()
		esperar(Regras.soltas(Config, Config.abrir - 0.01) == 0, "portão ainda abrindo")
		local ultima = Config.abrir + (Config.enxame.quantidade - 1) * Config.enxame.intervalo
		esperar(Regras.soltas(Config, ultima) == Config.enxame.quantidade, "saíram todas")
		esperar(Regras.soltas(Config, 999) == Config.enxame.quantidade, "nunca a mais")
		for t = Config.abrir, ultima, 0.1 do
			esperar(Regras.abertura(Config, t) == 1, `portão fechado em {t}`)
		end
		esperar(Regras.abertura(Config, 0) == 0, "começa fechado")
		esperar(Regras.abertura(Config, Regras.segundosDa(Config, "Portoes")) == 0, "termina fechado")
	end

	casos["cargueiro: o warp termina no lugar certo e sai pela frente"] = function()
		local longe, estica = Regras.warp(Config, "Chegando", 0)
		esperar(longe < -1000 and estica > 2, "vem de longe, esticado")
		longe, estica = Regras.warp(Config, "Chegando", Regras.segundosDa(Config, "Chegando"))
		esperar(longe == 0 and estica == 1, "para no lugar")
		longe, estica = Regras.warp(Config, "Canhoes", 5)
		esperar(longe == 0 and estica == 1, "fica parado")
		longe = Regras.warp(Config, "Partindo", 0)
		esperar(longe == 0, "sai do mesmo lugar")
		longe = Regras.warp(Config, "Partindo", Regras.segundosDa(Config, "Partindo"))
		esperar(longe > 1000, "some lá na frente")
	end

	casos["cargueiro: a mira anda na velocidade certa e para no alvo"] = function()
		local alvo = { x = 30, y = 40, z = 0 }
		local m = Regras.mirar({ x = 0, y = 0, z = 0 }, alvo, 10)
		esperar(math.abs(m.x - 6) < 1e-9 and math.abs(m.y - 8) < 1e-9, "anda 10")
		m = Regras.mirar(m, alvo, 999)
		esperar(m.x == 30 and m.y == 40 and m.z == 0, "não passa do alvo")
		m = Regras.mirar(alvo, alvo, 5)
		esperar(m.x == 30, "parada no alvo")
	end

	return casos
end
