--!strict
-- Contas da defesa e da vida do OVNI (M05). Módulo PURO: sem APIs do Roblox, testado com Lune.

export type Vetor = { x: number, y: number, z: number }

local Regras = {}

local POSITIVOS = {
	"alcance",
	"velocidadeTiro",
	"dano",
	"raioAcerto",
	"vidaTorre",
	"pontosTorre",
	"alturaTorre",
	"esperaRecuperar",
	"recuperaPorSegundo",
	"tempoRenascer",
	"tempoProtegido",
}

local function positivo(valor: any): boolean
	return type(valor) == "number" and valor > 0 and valor < math.huge
end

function Regras.validar(config: any): (boolean, string?)
	for _, campo in POSITIVOS do
		if not positivo(config[campo]) then
			return false, `{campo} deve ser um número positivo`
		end
	end
	local niveis = config.niveis
	if #niveis == 0 or niveis[1].desde ~= 0 then
		return false, "o primeiro nível deve começar em 0"
	end
	for n, nivel in niveis do
		if not positivo(nivel.torres) or not positivo(nivel.intervalo) then
			return false, `nível {n}: torres e intervalo devem ser números positivos`
		end
		if nivel.torres > #config.cruzamentos then
			return false, `nível {n}: mais torres do que cruzamentos`
		end
		local antes = niveis[n - 1]
		if antes and (nivel.desde <= antes.desde or nivel.torres < antes.torres) then
			return false, `nível {n}: deve vir depois do anterior e não ter menos torres`
		end
	end
	return true, nil
end

function Regras.nivel(config: any, tempo: number): number
	local atual = 1
	for n, nivel in config.niveis do
		if tempo >= nivel.desde then
			atual = n
		end
	end
	return atual
end

-- Onde fica cada torre, no chão. Com número par de quarteirões, o centro da cidade é um cruzamento.
function Regras.posicoes(config: any, cidade: any): { { x: number, z: number } }
	local passo = cidade.tamanhoQuarteirao + cidade.larguraRua
	local sobraX = if cidade.quarteiroesX % 2 == 0 then 0 else passo / 2
	local sobraZ = if cidade.quarteiroesZ % 2 == 0 then 0 else passo / 2
	local posicoes = {}
	for _, cruzamento in config.cruzamentos do
		table.insert(posicoes, { x = cruzamento[1] * passo + sobraX, z = cruzamento[2] * passo + sobraZ })
	end
	return posicoes
end

-- Direção (tamanho 1) para acertar um alvo que continua voando reto. Quem muda de direção escapa.
function Regras.mirar(origem: Vetor, alvo: Vetor, vel: Vetor, velocidadeTiro: number): Vetor
	local dx, dy, dz = alvo.x - origem.x, alvo.y - origem.y, alvo.z - origem.z
	-- Procura o tempo t em que o tiro e o alvo se encontram: |d + vel * t| = velocidadeTiro * t
	local a = vel.x ^ 2 + vel.y ^ 2 + vel.z ^ 2 - velocidadeTiro ^ 2
	local b = 2 * (dx * vel.x + dy * vel.y + dz * vel.z)
	local c = dx * dx + dy * dy + dz * dz
	if a < 0 then
		local t = (-b - math.sqrt(b * b - 4 * a * c)) / (2 * a)
		dx, dy, dz = dx + vel.x * t, dy + vel.y * t, dz + vel.z * t
	end
	local tamanho = math.sqrt(dx * dx + dy * dy + dz * dz)
	if tamanho < 1e-6 then
		return { x = 0, y = 1, z = 0 }
	end
	return { x = dx / tamanho, y = dy / tamanho, z = dz / tamanho }
end

-- O tiro foi de a até b neste passo. Passou a menos de raio do ponto p?
function Regras.acertou(a: Vetor, b: Vetor, p: Vetor, raio: number): boolean
	local abx, aby, abz = b.x - a.x, b.y - a.y, b.z - a.z
	local apx, apy, apz = p.x - a.x, p.y - a.y, p.z - a.z
	local comprimento2 = abx * abx + aby * aby + abz * abz
	local parte = 0
	if comprimento2 > 0 then
		parte = math.clamp((apx * abx + apy * aby + apz * abz) / comprimento2, 0, 1)
	end
	local x, y, z = apx - abx * parte, apy - aby * parte, apz - abz * parte
	return x * x + y * y + z * z <= raio * raio
end

function Regras.recuperar(vida: number, vidaMax: number, semDano: number, dt: number, config: any): number
	if vida <= 0 or vida >= vidaMax or semDano < config.esperaRecuperar then
		return vida
	end
	return math.min(vidaMax, vida + config.recuperaPorSegundo * dt)
end

-- Quanto o OVNI parece estragado (0 a 1). Só aparência: 0 acima do limite, 1 quase sem vida.
function Regras.estrago(vida: number, vidaMax: number, aparece: number): number
	if vida <= 0 or vidaMax <= 0 then
		return 0
	end
	return math.clamp(1 - vida / vidaMax / aparece, 0, 1)
end

return Regras
