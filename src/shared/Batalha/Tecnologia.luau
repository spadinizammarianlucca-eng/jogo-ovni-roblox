--!strict
-- Contas da tecnologia capturada (M22). Módulo PURO: sem APIs do Roblox, testado com Lune.

local Tecnologia = {}

function Tecnologia.validar(config: any): (boolean, string?)
	for campo, valor in config do
		if campo ~= "niveis" and (type(valor) ~= "number" or not (valor > 0 and valor < math.huge)) then
			return false, `{campo} deve ser um número positivo`
		end
	end
	if type(config.niveis) ~= "table" or #config.niveis == 0 then
		return false, "niveis deve ter pelo menos um nível"
	end
	local anterior = 0
	for n, pedacos in config.niveis do
		if type(pedacos) ~= "number" or pedacos <= anterior then
			return false, `niveis[{n}] deve ser maior que o anterior`
		end
		anterior = pedacos
	end
	return true, nil
end

function Tecnologia.nivel(config: any, pedacos: number): number
	local nivel = 0
	for n, precisa in config.niveis do
		if pedacos >= precisa then
			nivel = n
		end
	end
	return nivel
end

-- Quanto da barra está cheia (0 a 1) até o próximo nível. No último nível, fica cheia.
function Tecnologia.progresso(config: any, pedacos: number): number
	local nivel = Tecnologia.nivel(config, pedacos)
	local proximo = config.niveis[nivel + 1]
	if not proximo then
		return 1
	end
	local base = config.niveis[nivel] or 0
	return (pedacos - base) / (proximo - base)
end

function Tecnologia.dano(config: any, nivel: number): number
	return 1 + nivel * config.danoPorNivel
end

function Tecnologia.vidaMax(config: any, nivel: number, vida: number): number
	return math.round(vida * (1 + nivel * config.vidaPorNivel))
end

return Tecnologia
