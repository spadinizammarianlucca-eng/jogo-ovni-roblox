--!strict
-- Contas do voo do OVNI (M02).
-- Módulo PURO: não usa APIs do Roblox, só tabelas e números, para rodar também nos testes com Lune.

export type Vetor = { x: number, y: number, z: number }
export type Limites = { min: Vetor, max: Vetor }

local Fisica = {}

function Fisica.validarConfig(config: any): (boolean, string?)
	local campos = {
		"velocidadeMax",
		"velocidadeVerticalMax",
		"aceleracao",
		"freio",
		"velocidadeParado",
		"margem",
		"giro",
		"alturaMin",
	}
	for _, campo in campos do
		local valor = config[campo]
		if type(valor) ~= "number" or valor ~= valor or valor <= 0 or valor == math.huge then
			return false, `config.{campo} deve ser um número positivo`
		end
	end
	return true, nil
end

-- O cliente controla os valores da entrada: NaN vira 0 e o resto fica entre -1 e 1.
function Fisica.sanear(valor: any): number
	if type(valor) ~= "number" or valor ~= valor then
		return 0
	end
	return math.clamp(valor, -1, 1)
end

-- Transforma "direita/frente" (visto pela câmera) em direção no mapa. O tamanho nunca passa de 1.
function Fisica.direcaoNoMapa(olharX: number, olharZ: number, direita: any, frente: any): (number, number)
	local tamanho = math.sqrt(olharX * olharX + olharZ * olharZ)
	if tamanho ~= tamanho or tamanho == math.huge or tamanho < 1e-4 then
		olharX, olharZ, tamanho = 0, -1, 1
	end
	local fx, fz = olharX / tamanho, olharZ / tamanho
	local d, f = Fisica.sanear(direita), Fisica.sanear(frente)
	local x = fx * f - fz * d
	local z = fz * f + fx * d
	local forca = math.sqrt(x * x + z * z)
	if forca > 1 then
		x, z = x / forca, z / forca
	end
	return x, z
end

-- Área em que o centro do OVNI pode ficar.
function Fisica.limitesDoVoo(config: any, mapa: Limites): Limites
	return {
		min = { x = mapa.min.x + config.margem, y = mapa.min.y + config.alturaMin, z = mapa.min.z + config.margem },
		max = { x = mapa.max.x - config.margem, y = mapa.max.y - config.margem, z = mapa.max.z - config.margem },
	}
end

local function limitarEixo(v: number, pos: number, min: number, max: number, velMax: number, dt: number): number
	if pos + v * dt > max then
		return math.max((max - pos) / dt, -velMax)
	elseif pos + v * dt < min then
		return math.min((min - pos) / dt, velMax)
	end
	return v
end

-- Calcula a nova velocidade depois de dt segundos.
-- direcao: x e z no mapa (tamanho até 1) e y para subir (+1) ou descer (-1).
function Fisica.passo(config: any, vel: Vetor, pos: Vetor, direcao: Vetor, limites: Limites, dt: number): Vetor
	if dt <= 0 then
		return vel
	end
	local vx, vy, vz = vel.x, vel.y, vel.z
	local desliza = math.exp(-config.freio * dt)
	local muda = config.aceleracao * dt

	if direcao.x ~= 0 or direcao.z ~= 0 then
		local dx = direcao.x * config.velocidadeMax - vx
		local dz = direcao.z * config.velocidadeMax - vz
		local falta = math.sqrt(dx * dx + dz * dz)
		local parte = if falta > muda then muda / falta else 1
		vx += dx * parte
		vz += dz * parte
	else
		vx *= desliza
		vz *= desliza
		if math.sqrt(vx * vx + vz * vz) < config.velocidadeParado then
			vx, vz = 0, 0
		end
	end

	if direcao.y ~= 0 then
		local dy = direcao.y * config.velocidadeVerticalMax - vy
		vy += math.clamp(dy, -muda, muda)
	else
		vy *= desliza
		if math.abs(vy) < config.velocidadeParado then
			vy = 0
		end
	end

	local min, max = limites.min, limites.max
	return {
		x = limitarEixo(vx, pos.x, min.x, max.x, config.velocidadeMax, dt),
		y = limitarEixo(vy, pos.y, min.y, max.y, config.velocidadeVerticalMax, dt),
		z = limitarEixo(vz, pos.z, min.z, max.z, config.velocidadeMax, dt),
	}
end

-- Gira de um ângulo até outro pelo lado mais curto, sem passar de `giro` radianos por segundo (M08).
function Fisica.virar(atual: number, alvo: number, giro: number, dt: number): number
	if atual ~= atual or alvo ~= alvo then
		return if atual == atual then atual else 0
	end
	local falta = (alvo - atual + math.pi) % (2 * math.pi) - math.pi
	return atual + math.clamp(falta, -giro * dt, giro * dt)
end

return Fisica
