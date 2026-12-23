--!strict
-- Contas do laser e da bomba (M03). Módulo PURO: sem APIs do Roblox, testado com Lune.
-- O servidor usa para saber onde acertou, e o cliente usa para desenhar o mesmo caminho.

export type Vetor = { x: number, y: number, z: number }

local Trajetoria = {}

local GIRO_INICIAL = 2 -- radianos por segundo
local GIRO_POR_SEGUNDO = 10 -- a curva vai fechando, para o laser nunca ficar rodando em volta do alvo

local function menos(a: Vetor, b: Vetor): Vetor
	return { x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }
end

local function tamanho(v: Vetor): number
	return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
end

local function anguloEntre(a: Vetor, b: Vetor): number
	local produto = tamanho(a) * tamanho(b)
	if produto < 1e-9 then
		return 0
	end
	return math.acos(math.clamp((a.x * b.x + a.y * b.y + a.z * b.z) / produto, -1, 1))
end

-- Escolhe o alvo mais perto da mira. Devolve a posição dele na lista, ou nil se não houver nenhum.
function Trajetoria.escolherAlvo(
	origem: Vetor,
	mira: Vetor,
	alvos: { Vetor },
	alcance: number,
	coneGraus: number
): number?
	local melhor, melhorNota = nil, math.huge
	for n, alvo in alvos do
		local ate = menos(alvo, origem)
		local distancia = tamanho(ate)
		local angulo = anguloEntre(mira, ate)
		if distancia <= alcance and angulo <= math.rad(coneGraus) then
			-- Com ângulos parecidos, prefere o mais perto.
			local nota = angulo + distancia / alcance * 0.5
			if nota < melhorNota then
				melhor, melhorNota = n, nota
			end
		end
	end
	return melhor
end

-- Move o laser. direcao tem tamanho 1; idade é há quantos segundos ele saiu.
function Trajetoria.passoLaser(
	pos: Vetor,
	direcao: Vetor,
	alvo: Vetor?,
	velocidade: number,
	idade: number,
	dt: number
): (Vetor, Vetor)
	local nova = direcao
	if alvo then
		local ate = menos(alvo, pos)
		local distancia = tamanho(ate)
		if distancia <= velocidade * dt then
			return alvo, direcao
		end
		local certa = { x = ate.x / distancia, y = ate.y / distancia, z = ate.z / distancia }
		local angulo = anguloEntre(direcao, certa)
		local giro = (GIRO_INICIAL + GIRO_POR_SEGUNDO * idade) * dt
		local parte = if angulo <= giro then 1 else giro / angulo
		local misturada = {
			x = direcao.x + (certa.x - direcao.x) * parte,
			y = direcao.y + (certa.y - direcao.y) * parte,
			z = direcao.z + (certa.z - direcao.z) * parte,
		}
		local t = tamanho(misturada)
		nova = if t > 1e-6 then { x = misturada.x / t, y = misturada.y / t, z = misturada.z / t } else certa
	end
	local passo = velocidade * dt
	return { x = pos.x + nova.x * passo, y = pos.y + nova.y * passo, z = pos.z + nova.z * passo }, nova
end

-- Move a bomba, que cai com o embalo que o OVNI tinha.
function Trajetoria.passoBomba(pos: Vetor, vel: Vetor, gravidade: number, dt: number): (Vetor, Vetor)
	local nova = { x = vel.x, y = vel.y - gravidade * dt, z = vel.z }
	return { x = pos.x + nova.x * dt, y = pos.y + nova.y * dt, z = pos.z + nova.z * dt }, nova
end

return Trajetoria
