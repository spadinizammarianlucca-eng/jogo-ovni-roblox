--!strict
-- Contas da batalha das naves-mãe (M24). Módulo PURO: sem APIs do Roblox, testado com Lune.

local Warp = require("./Cargueiro")

local NavesMae = {}

local ORDEM = { "Chegando", "Protegendo", "Rival", "Evacuando", "Laser", "Queda" }

local function positivo(valor: any): boolean
	return type(valor) == "number" and valor > 0 and valor < math.huge
end

function NavesMae.duracao(config: any): number
	return Warp.duracao(config)
end

function NavesMae.segundosDa(config: any, fase: string): number
	return Warp.segundosDa(config, fase)
end

function NavesMae.validar(config: any): (boolean, string?)
	for campo, valor in config do
		if type(valor) == "number" and not positivo(valor) then
			return false, `{campo} deve ser um número positivo`
		end
	end
	for _, grupo in { "enxame", "diferenca" } do
		for campo, valor in config[grupo] do
			if not positivo(valor) then
				return false, `{grupo}.{campo} deve ser um número positivo`
			end
		end
	end
	for n, nome in ORDEM do
		local fase = config.fases[n]
		if not fase or fase.nome ~= nome or not positivo(fase.segundos) then
			return false, `a fase {n} deve ser {nome}`
		end
	end
	local laser, queda = NavesMae.segundosDa(config, "Laser"), NavesMae.segundosDa(config, "Queda")
	if config.carregarLaser >= config.quebrarEscudo or config.quebrarEscudo >= laser then
		return false, "o escudo deve quebrar depois de o laser sair e antes de ele acabar"
	end
	if config.segundosCaindo > queda or config.partida >= queda then
		return false, "a queda acaba antes da hora"
	end
	if config.enxame.intervalo * config.enxame.quantidade > NavesMae.segundosDa(config, "Evacuando") then
		return false, "o enxame não consegue sair a tempo"
	end
	return true, nil
end

-- atras: quantos pontos a equipe está atrás. passou e falta: segundos de rodada.
function NavesMae.deveVir(config: any, equipe: string, atras: number, passou: number, falta: number): boolean
	return atras >= config.diferenca[equipe]
		and passou >= config.esperaInicial
		and falta >= NavesMae.duracao(config) + config.sobraDepois
end

-- A fase seguinte, ou nil se ainda não é hora. destruida: a nave do ataque ficou sem vida.
function NavesMae.proxima(config: any, fase: string, t: number, destruida: boolean): string?
	if fase == "Evacuando" and destruida then
		return "Queda"
	end
	for n, nome in ORDEM do
		if nome == fase and t >= config.fases[n].segundos then
			return ORDEM[n + 1] or "Destroco"
		end
	end
	return nil
end

-- Onde está cada nave-mãe. salva: a da defesa venceu.
-- Devolve "Fora", "Voando" (com a distância até o lugar e quanto está esticada) ou "Caindo" (com a queda de 0 a 1).
function NavesMae.nave(config: any, defesa: boolean, fase: string, t: number, salva: boolean): (string, number, number)
	local chega = if defesa then "Chegando" else "Rival"
	if fase == chega then
		return "Voando",
			Warp.warp(
				{ fases = { { nome = "Chegando", segundos = NavesMae.segundosDa(config, fase) } } },
				"Chegando",
				t
			)
	elseif not defesa and (fase == "Chegando" or fase == "Protegendo") then
		return "Fora", 0, 1
	elseif fase ~= "Queda" and fase ~= "Destroco" then
		return "Voando", 0, 1
	end
	if salva ~= defesa then
		local caiu = if fase == "Destroco" then 1 else math.clamp(t / config.segundosCaindo, 0, 1)
		return "Caindo", caiu * caiu, 1
	end
	if fase == "Destroco" then
		return "Fora", 0, 1
	elseif t < config.partida then
		return "Voando", 0, 1
	end
	local resta = NavesMae.segundosDa(config, "Queda") - config.partida
	return "Voando", Warp.warp({ fases = { { nome = "Partindo", segundos = resta } } }, "Partindo", t - config.partida)
end

-- De 0 (desligado) a 1.
function NavesMae.escudo(config: any, fase: string, t: number): number
	if fase == "Rival" then
		return math.clamp(t - 1, 0, 1)
	elseif fase == "Evacuando" then
		return 1
	elseif fase == "Laser" and t < config.quebrarEscudo then
		return 1
	end
	return 0
end

-- Quantas navezinhas já deveriam ter saído, com a evacuação começada há t segundos.
function NavesMae.soltas(config: any, t: number): number
	return math.min(config.enxame.quantidade, t // config.enxame.intervalo)
end

function NavesMae.vida(config: any, jogadores: number): number
	return config.vida + config.vidaPorJogador * math.max(0, jogadores - 1)
end

return NavesMae
