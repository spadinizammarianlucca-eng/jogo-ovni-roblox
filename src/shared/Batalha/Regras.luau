--!strict
-- Contas da batalha entre as equipes (M21). Módulo PURO: sem APIs do Roblox, testado com Lune.

export type Vetor = { x: number, y: number, z: number }

local Regras = {}

local function positivo(valor: any): boolean
	return type(valor) == "number" and valor > 0 and valor < math.huge
end

function Regras.validar(config: any): (boolean, string?)
	for campo, valor in config do
		if campo ~= "robo" and not positivo(valor) then
			return false, `{campo} deve ser um número positivo`
		end
	end
	for campo, valor in config.robo do
		if not positivo(valor) then
			return false, `robo.{campo} deve ser um número positivo`
		end
	end
	if config.maxNavesPorEquipe < config.navesPorEquipe then
		return false, "maxNavesPorEquipe não pode ser menor que navesPorEquipe"
	end
	if config.robo.alturaMax <= config.robo.alturaMin then
		return false, "robo.alturaMax deve ser maior que robo.alturaMin"
	end
	return true, nil
end

-- A primeira nave no caminho de um tiro que sai de "origem". direcao tem tamanho 1.
-- Devolve a posição dela na lista e a distância, ou nil se o tiro não passa perto de nenhuma.
function Regras.primeiraNoCaminho(
	origem: Vetor,
	direcao: Vetor,
	alcance: number,
	centros: { Vetor },
	raios: number | { number }, -- um para todos, ou um para cada centro
	ajuda: number?
): (number?, number)
	local melhor, menor = nil, math.huge
	for n, centro in centros do
		local x, y, z = centro.x - origem.x, centro.y - origem.y, centro.z - origem.z
		local t = math.clamp(x * direcao.x + y * direcao.y + z * direcao.z, 0, alcance)
		local fx, fy, fz = x - direcao.x * t, y - direcao.y * t, z - direcao.z * t
		local limite = (if type(raios) == "table" then raios[n] else raios) + (ajuda or 0) * t
		if fx * fx + fy * fy + fz * fz <= limite * limite and t < menor then
			melhor, menor = n, t
		end
	end
	return melhor, menor
end

-- Um laser derruba um prédio inteiro, mas nunca uma nave cheia de vida com um golpe só.
function Regras.danoDoPoder(config: any, dano: number, vidaMax: number): number
	return math.min(dano * config.danoPoderEmNave, vidaMax * config.maxDoPoder)
end

-- Quanto vale derrubar uma nave, de 5 em 5.
function Regras.pontosDaNave(config: any, vidaMax: number): number
	return math.max(5, math.round(vidaMax * config.pontosPorVida / 5) * 5)
end

function Regras.pontosDaProtecao(config: any, prediosDePe: number, total: number): number
	if total <= 0 then
		return 0
	end
	return math.round(config.pontosProtecao * prediosDePe / total)
end

-- Quantas naves do computador entram numa equipe.
function Regras.robos(config: any, daEquipe: number, daOutra: number): number
	local tamanho = math.min(math.max(config.navesPorEquipe, daOutra), config.maxNavesPorEquipe)
	return math.max(0, tamanho - daEquipe)
end

-- Quem venceu a rodada, ou nil se empatou. Sem nenhum prédio de pé, vence quem ataca a cidade.
function Regras.vencedor(equipes: any, pontos: { [string]: number }, prediosDePe: number): string?
	local melhor, maior, empate = nil, -1, false
	for _, equipe in equipes do
		if equipe.atacaCidade and prediosDePe <= 0 then
			return equipe.id
		end
		local dela = pontos[equipe.id] or 0
		if dela > maior then
			melhor, maior, empate = equipe.id, dela, false
		elseif dela == maior then
			empate = true
		end
	end
	return if empate then nil else melhor
end

-- Para onde uma nave do computador vai: chega perto do alvo e dá voltas em torno dele.
-- lado é 1 ou -1 (o sentido da volta). Devolve a direção no formato de Fisica.passo.
function Regras.pilotar(pos: Vetor, alvo: Vetor, lado: number, altura: number, distancia: number): Vetor
	local dx, dz = alvo.x - pos.x, alvo.z - pos.z
	local longe = math.sqrt(dx * dx + dz * dz)
	if longe < 1e-3 then
		dx, dz, longe = 1, 0, 1
	end
	local ux, uz = dx / longe, dz / longe
	-- Longe, vai reto; na distância certa, só gira; perto demais, se afasta.
	local reto = math.clamp((longe - distancia) / 40, -1, 1)
	local volta = lado * (1 - 0.7 * math.abs(reto))
	local x, z = ux * reto - uz * volta, uz * reto + ux * volta
	local forca = math.sqrt(x * x + z * z)
	if forca > 1 then
		x, z = x / forca, z / forca
	end
	local falta = altura - pos.y
	return { x = x, y = if math.abs(falta) < 4 then 0 else math.clamp(falta / 25, -1, 1), z = z }
end

return Regras
