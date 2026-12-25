--!strict
-- Contas dos cargueiros (M23, M27). Módulo PURO: sem APIs do Roblox, testado com Lune.

export type Vetor = { x: number, y: number, z: number }

local Cargueiro = {}

local function positivo(valor: any): boolean
	return type(valor) == "number" and valor > 0 and valor < math.huge
end

function Cargueiro.duracao(config: any): number
	local total = 0
	for _, fase in config.fases do
		total += fase.segundos
	end
	return total
end

function Cargueiro.segundosDa(config: any, nome: string): number
	for _, fase in config.fases do
		if fase.nome == nome then
			return fase.segundos
		end
	end
	return 0
end

function Cargueiro.validar(config: any): (boolean, string?)
	for campo, valor in config do
		if type(valor) == "number" and not positivo(valor) then
			return false, `{campo} deve ser um número positivo`
		end
	end
	for campo, valor in config.enxame do
		if not positivo(valor) then
			return false, `enxame.{campo} deve ser um número positivo`
		end
	end
	for id, nave in config.naves do
		if not positivo(nave.escala) or #nave.canhoes ~= 3 or #nave.portoes ~= 2 then
			return false, `naves.{id} está incompleta`
		end
	end
	for _, nome in { "Chegando", "Canhoes", "Portoes", "Partindo" } do
		if not positivo(Cargueiro.segundosDa(config, nome)) then
			return false, `falta a fase {nome}`
		end
	end
	if config.carregar >= Cargueiro.segundosDa(config, "Canhoes") then
		return false, "carregar demora mais que a fase dos canhões"
	end
	if config.intervalo <= Cargueiro.duracao(config) then
		return false, "o cargueiro voltaria antes de ir embora"
	end
	local saida = config.abrir * 2 + config.enxame.intervalo * (config.enxame.quantidade - 1)
	if saida > Cargueiro.segundosDa(config, "Portoes") then
		return false, "o enxame não consegue sair antes de o portão fechar"
	end
	return true, nil
end

-- passou e falta: segundos de rodada. vieram: quantas vezes já veio nesta rodada.
-- As horas são fixas: se ele atrasar esperando as naves-mãe, a vez seguinte não atrasa.
function Cargueiro.deveVir(config: any, passou: number, falta: number, vieram: number): boolean
	return passou >= config.esperaInicial + vieram * config.intervalo
		and falta >= Cargueiro.duracao(config) + config.sobraDepois
end

-- A fase numa idade (segundos desde que apareceu) e há quanto tempo ela começou. nil quando já foi embora.
function Cargueiro.fase(config: any, idade: number): (string?, number)
	local resta = math.max(0, idade)
	for _, fase in config.fases do
		if resta < fase.segundos then
			return fase.nome, resta
		end
		resta -= fase.segundos
	end
	return nil, 0
end

-- Quantas navezinhas já deveriam ter saído, com a fase dos portões começada há t segundos.
function Cargueiro.soltas(config: any, t: number): number
	if t < config.abrir then
		return 0
	end
	return math.min(config.enxame.quantidade, 1 + (t - config.abrir) // config.enxame.intervalo)
end

-- De 0 (fechado) a 1 (aberto).
function Cargueiro.abertura(config: any, t: number): number
	local fim = Cargueiro.segundosDa(config, "Portoes")
	return math.clamp(math.min(t, fim - t) / config.abrir, 0, 1)
end

-- O warp. Devolve quanto falta para o lugar (para trás é negativo), em studs, e quanto a nave está esticada.
function Cargueiro.warp(config: any, fase: string, t: number): (number, number)
	if fase == "Chegando" then
		-- Chega voando e freia de uma vez.
		local resta = (1 - math.clamp(t / (config.fases[1].segundos * 0.6), 0, 1)) ^ 4
		return -2600 * resta, 1 + 5 * resta
	elseif fase == "Partindo" then
		-- Recua um pouquinho, juntando força, e dispara.
		local parte = math.clamp(t / Cargueiro.segundosDa(config, "Partindo"), 0, 1)
		if parte < 0.55 then
			return -18 * math.sin(parte / 0.55 * math.pi / 2), 1
		end
		local foi = ((parte - 0.55) / 0.45) ^ 3
		return -18 + 3200 * foi, 1 + 7 * foi
	end
	return 0, 1
end

-- Leva a mira do laser até o alvo, sem passar da velocidade dela.
function Cargueiro.mirar(mira: Vetor, alvo: Vetor, passo: number): Vetor
	local x, y, z = alvo.x - mira.x, alvo.y - mira.y, alvo.z - mira.z
	local longe = math.sqrt(x * x + y * y + z * z)
	if longe <= passo then
		return { x = alvo.x, y = alvo.y, z = alvo.z }
	end
	local parte = passo / longe
	return { x = mira.x + x * parte, y = mira.y + y * parte, z = mira.z + z * parte }
end

return Cargueiro
