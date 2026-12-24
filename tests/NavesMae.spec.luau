local Classes = require("../src/shared/Config/Classes")
local Config = require("../src/shared/Config/NavesMae")
local ConfigInvasao = require("../src/shared/Config/Invasao")
local Equipes = require("../src/shared/Config/Equipes")
local Modelos = require("../src/shared/Config/Modelos")
local Regras = require("../src/shared/Batalha/NavesMae")
local RegrasClasses = require("../src/shared/Classes/Regras")

local function ehClasse(id: string): boolean
	for _, classe in Classes do
		if classe.id == id then
			return true
		end
	end
	return false
end

return function(esperar)
	local casos = {}

	casos["naves-mãe: configuração padrão é válida, e a ruim é recusada"] = function()
		local ok, erro = Regras.validar(Config)
		esperar(ok, tostring(erro))
		for campo, valor in Config do
			if type(valor) == "number" then
				local c = table.clone(Config) :: any
				c[campo] = 0
				esperar(not Regras.validar(c), `deveria recusar {campo}`)
			end
		end
		local c = table.clone(Config) :: any
		c.quebrarEscudo = 99
		esperar(not Regras.validar(c), "escudo que nunca quebra")
		c = table.clone(Config) :: any
		c.fases = { Config.fases[1] }
		esperar(not Regras.validar(c), "sem fases")
	end

	casos["naves-mãe: cada equipe tem a sua, com modelo e navezinhas"] = function()
		local extras = {}
		for _, extra in Config.modelos do
			extras[extra.id] = true
			esperar(not ehClasse(extra.id), `{extra.id} não pode ser uma classe`)
		end
		for _, equipe in Equipes do
			local dados = Config.naves[equipe.id]
			esperar(dados ~= nil and #dados.torres == 3, equipe.id)
			esperar(Modelos[dados.modelo] ~= nil, `falta o modelo {dados.modelo}`)
			esperar(extras[dados.modelo] or ehClasse(dados.modelo), "ninguém carrega o modelo")
			local enxame = RegrasClasses.porId(Classes, dados.enxame)
			esperar(enxame and RegrasClasses.equipeDe(Equipes, enxame) == equipe, `enxame de {equipe.id}`)
			esperar(Config.diferenca[equipe.id] ~= nil, `diferença de {equipe.id}`)
		end
	end

	casos["naves-mãe: só vêm quando a equipe perde por bastante e dá tempo"] = function()
		local passou, falta = Config.esperaInicial, Regras.duracao(Config) + Config.sobraDepois
		esperar(passou + falta <= ConfigInvasao.duracaoRodada, "cabe numa rodada")
		for _, equipe in Equipes do
			local d = Config.diferenca[equipe.id]
			esperar(Regras.deveVir(Config, equipe.id, d, passou, falta), "perdendo e com tempo")
			esperar(not Regras.deveVir(Config, equipe.id, d - 1, passou, falta), "quase")
			esperar(not Regras.deveVir(Config, equipe.id, d, passou - 1, falta), "cedo demais")
			esperar(not Regras.deveVir(Config, equipe.id, d, passou, falta - 1), "tarde demais")
		end
	end

	casos["naves-mãe: as fases vão em ordem até o destroço"] = function()
		local fase, vistas = "Chegando", 0
		while fase ~= "Destroco" do
			local segundos = Regras.segundosDa(Config, fase)
			esperar(Regras.proxima(Config, fase, segundos - 0.01, false) == nil, `{fase} acabou cedo`)
			fase = Regras.proxima(Config, fase, segundos, false) :: string
			vistas += 1
		end
		esperar(vistas == #Config.fases, "passou por todas")
		esperar(Regras.proxima(Config, "Destroco", 9999, false) == nil, "o destroço fica")
	end

	casos["naves-mãe: destruir a do ataque pula o laser, mas só na evacuação"] = function()
		esperar(Regras.proxima(Config, "Evacuando", 0.1, true) == "Queda", "salvou")
		esperar(Regras.proxima(Config, "Protegendo", 0.1, true) == nil, "antes não vale")
		esperar(Regras.proxima(Config, "Laser", 0.1, true) == nil, "depois também não")
	end

	casos["naves-mãe: quem perde cai, e quem vence vai embora"] = function()
		for _, salva in { false, true } do
			local vencedora, perdedora = salva, not salva
			local fim = Regras.segundosDa(Config, "Queda")
			local modo, caiu = Regras.nave(Config, perdedora, "Queda", 0, salva)
			esperar(modo == "Caindo" and caiu == 0, "começa a cair de cima")
			modo, caiu = Regras.nave(Config, perdedora, "Destroco", 0, salva)
			esperar(modo == "Caindo" and caiu == 1, "fica no chão")
			local longe
			modo, longe = Regras.nave(Config, vencedora, "Queda", Config.partida - 0.1, salva)
			esperar(modo == "Voando" and longe == 0, "vê a outra cair")
			modo, longe = Regras.nave(Config, vencedora, "Queda", fim, salva)
			esperar(modo == "Voando" and longe > 1000, "vai embora")
			esperar(Regras.nave(Config, vencedora, "Destroco", 0, salva) == "Fora", "sumiu")
		end
	end

	casos["naves-mãe: a do ataque só aparece na hora dela"] = function()
		esperar(Regras.nave(Config, false, "Protegendo", 5, false) == "Fora", "ainda não veio")
		local modo, longe, estica = Regras.nave(Config, false, "Rival", 0, false)
		esperar(modo == "Voando" and longe < -1000 and estica > 2, "vem de longe")
		modo, longe, estica = Regras.nave(Config, true, "Rival", 0, false)
		esperar(modo == "Voando" and longe == 0 and estica == 1, "a da defesa fica parada")
	end

	casos["naves-mãe: o escudo liga, segura um pouco do laser e quebra"] = function()
		esperar(Regras.escudo(Config, "Protegendo", 5) == 0, "desligado")
		esperar(Regras.escudo(Config, "Rival", 3) == 1, "ligado")
		esperar(Regras.escudo(Config, "Laser", Config.carregarLaser) == 1, "segura")
		esperar(Regras.escudo(Config, "Laser", Config.quebrarEscudo) == 0, "quebrou")
		esperar(Regras.escudo(Config, "Queda", 0) == 0, "não volta")
	end

	casos["naves-mãe: as navezinhas saem todas, e mais jogadores dão mais vida"] = function()
		esperar(Regras.soltas(Config, 0) == 0, "nenhuma no começo")
		esperar(Regras.soltas(Config, Regras.segundosDa(Config, "Evacuando")) == Config.enxame.quantidade, "todas")
		esperar(Regras.vida(Config, 0) == Config.vida, "sem jogador na defesa")
		esperar(Regras.vida(Config, 1) == Config.vida, "um jogador")
		esperar(Regras.vida(Config, 3) == Config.vida + 2 * Config.vidaPorJogador, "três jogadores")
	end

	return casos
end
