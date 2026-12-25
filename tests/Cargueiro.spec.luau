local Classes = require("../src/shared/Config/Classes")
local Config = require("../src/shared/Config/Cargueiro")
local ConfigInvasao = require("../src/shared/Config/Invasao")
local ConfigNavesMae = require("../src/shared/Config/NavesMae")
local Equipes = require("../src/shared/Config/Equipes")
local Modelos = require("../src/shared/Config/Modelos")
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

	casos["cargueiro: cada equipe tem o seu, com modelo e navezinhas"] = function()
		local carregados = {}
		for _, lista in { Classes :: any, Config.modelos, ConfigNavesMae.modelos } do
			for _, modelo in lista do
				esperar(not carregados[modelo.id], `modelo repetido: {modelo.id}`)
				carregados[modelo.id] = true
			end
		end
		for _, equipe in Equipes do
			local nave = Config.naves[equipe.id]
			esperar(nave ~= nil and #nave.canhoes == 3 and #nave.portoes == 2, equipe.id)
			esperar(carregados[nave.modelo] ~= nil, `ninguém carrega o modelo {nave.modelo}`)
			esperar(Modelos[nave.modelo] ~= nil, `falta o modelo {nave.modelo}`)
			local enxame = RegrasClasses.porId(Classes, nave.enxame)
			esperar(enxame.id == nave.enxame, `enxame de {equipe.id}`)
			esperar(RegrasClasses.equipeDe(Equipes, enxame) == equipe, `enxame de {equipe.id}`)
		end
		local semCanhao = table.clone(Config) :: any
		semCanhao.naves = { Terra = { escala = 6, canhoes = {}, portoes = Config.naves.Terra.portoes } }
		esperar(not Regras.validar(semCanhao), "nave sem canhões")
	end

	casos["cargueiro: vem pelo relógio, e só com tempo de ir embora"] = function()
		local passou, falta = Config.esperaInicial, Regras.duracao(Config) + Config.sobraDepois
		esperar(Regras.deveVir(Config, passou, falta, 0), "na hora e com tempo")
		esperar(not Regras.deveVir(Config, passou - 1, falta, 0), "cedo demais")
		esperar(not Regras.deveVir(Config, passou, falta - 1, 0), "tarde demais")
		local colado = table.clone(Config) :: any
		colado.intervalo = Regras.duracao(Config)
		esperar(not Regras.validar(colado), "voltaria antes de ir embora")
	end

	-- Passa uma rodada inteira, segundo a segundo. De ocupadoDe a ocupadoAte, as naves-mãe estão lutando.
	local function chegadas(ocupadoDe: number, ocupadoAte: number): { number }
		local vezes, livreEm = {}, 0
		for passou = 0, ConfigInvasao.duracaoRodada do
			local livre = passou >= livreEm and not (passou >= ocupadoDe and passou < ocupadoAte)
			if livre and Regras.deveVir(Config, passou, ConfigInvasao.duracaoRodada - passou, #vezes) then
				table.insert(vezes, passou)
				livreEm = passou + Regras.duracao(Config)
			end
		end
		return vezes
	end

	casos["cargueiro: vem a cada 55 segundos, 3 vezes por rodada"] = function()
		local vezes = chegadas(0, 0)
		esperar(#vezes == 3, `veio {#vezes} vezes`)
		esperar(vezes[2] - vezes[1] == 55 and vezes[3] - vezes[2] == 55, "a cada 55 segundos")
	end

	casos["cargueiro: espera as naves-mãe, e a vez seguinte não atrasa"] = function()
		local normal, vezes = chegadas(0, 0), chegadas(52, 94)
		esperar(vezes[2] == 94, "veio logo que elas terminaram")
		esperar(vezes[3] == normal[3], "a terceira veio na hora de sempre")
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
