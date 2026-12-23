local Config = require("../src/shared/Config/Voo")
local ConfigCidade = require("../src/shared/Config/Cidade")
local Fisica = require("../src/shared/Voo/Fisica")
local Layout = require("../src/shared/Cidade/Layout")

local DT = 1 / 60
local PARADO = { x = 0, y = 0, z = 0 }

local function v(x: number, y: number, z: number)
	return { x = x, y = y, z = z }
end

local function perto(a: number, b: number, folga: number?): boolean
	return math.abs(a - b) <= (folga or 1e-6)
end

return function(esperar)
	local casos = {}
	local limites = Fisica.limitesDoVoo(Config, Layout.gerar(ConfigCidade).limites)
	local longe = { min = v(-1e6, -1e6, -1e6), max = v(1e6, 1e6, 1e6) }

	-- Voa por alguns segundos, como o jogo faz a 60 passos por segundo.
	local function voar(vel, pos, direcao, area, segundos: number)
		for _ = 1, math.floor(segundos / DT + 0.5) do
			vel = Fisica.passo(Config, vel, pos, direcao, area, DT)
			pos = v(pos.x + vel.x * DT, pos.y + vel.y * DT, pos.z + vel.z * DT)
		end
		return vel, pos
	end

	casos["voo: config padrão é válida e config ruim é recusada"] = function()
		esperar(Fisica.validarConfig(Config), "a config padrão deveria ser válida")
		for _, ruim in { 0, -1, 0 / 0, math.huge, "10" } do
			local c = table.clone(Config) :: any
			c.freio = ruim
			esperar(not Fisica.validarConfig(c), `freio = {ruim} deveria ser recusado`)
		end
	end

	casos["voo: vira pelo lado mais curto, sem passar do alvo"] = function()
		esperar(perto(Fisica.virar(0, 0.05, 7, DT), 0.05), "perto do alvo, chega nele")
		esperar(perto(Fisica.virar(0, 2, 7, DT), 7 * DT), "longe, gira no limite")
		esperar(Fisica.virar(3, -3, 7, DT) > 3, "de 3 para -3 o caminho curto é aumentando")
		esperar(perto(Fisica.virar(1, 0 / 0, 7, DT), 1), "câmera estragada não gira")
		local angulo = 0
		for _ = 1, 60 do
			angulo = Fisica.virar(angulo, math.pi - 0.01, Config.giro, DT)
		end
		esperar(perto(angulo, math.pi - 0.01), "meia volta em menos de um segundo")
	end

	casos["voo: chega na velocidade máxima e não passa dela"] = function()
		local vel = voar(PARADO, PARADO, v(1, 0, 0), longe, 3)
		esperar(perto(vel.x, Config.velocidadeMax), `velocidade {vel.x}`)
	end

	casos["voo: na diagonal não fica mais rápido"] = function()
		local x, z = Fisica.direcaoNoMapa(0, -1, 1, 1)
		local vel = voar(PARADO, PARADO, v(x, 0, z), longe, 3)
		esperar(perto(math.sqrt(vel.x ^ 2 + vel.z ^ 2), Config.velocidadeMax), "diagonal diferente do máximo")
	end

	casos["voo: tem embalo ao soltar as teclas, e depois para"] = function()
		local vel, pos = voar(v(Config.velocidadeMax, 0, 0), PARADO, PARADO, longe, 0.5)
		esperar(vel.x > Config.velocidadeMax * 0.3, `freou demais: {vel.x}`)
		esperar(vel.x < Config.velocidadeMax, "não freou")
		vel, pos = voar(vel, pos, PARADO, longe, 6)
		esperar(vel.x == 0, `não parou: {vel.x}`)
		esperar(pos.x > 20 and pos.x < 120, `deslizou {pos.x} studs`)
	end

	casos["voo: frente segue a câmera"] = function()
		local x, z = Fisica.direcaoNoMapa(0, -1, 0, 1)
		esperar(perto(x, 0) and perto(z, -1), "frente olhando para -Z")
		x, z = Fisica.direcaoNoMapa(5, 0, 0, 1)
		esperar(perto(x, 1) and perto(z, 0), "frente olhando para +X")
		x, z = Fisica.direcaoNoMapa(0, -1, 1, 0)
		esperar(perto(x, 1) and perto(z, 0), "direita olhando para -Z")
		x, z = Fisica.direcaoNoMapa(1, 0, 1, 0)
		esperar(perto(x, 0) and perto(z, 1), "direita olhando para +X")
	end

	casos["voo: entrada trapaceira não passa do limite"] = function()
		for _, ruim in { 1000, -1000, math.huge, 0 / 0 } do
			local x, z = Fisica.direcaoNoMapa(ruim, ruim, ruim, ruim)
			local forca = math.sqrt(x * x + z * z)
			esperar(forca == forca and forca <= 1 + 1e-9, `entrada {ruim} deu força {forca}`)
		end
		esperar(Fisica.sanear(0 / 0) == 0, "NaN deveria virar 0")
		esperar(Fisica.sanear("x") == 0, "texto deveria virar 0")
		esperar(Fisica.sanear(50) == 1, "50 deveria virar 1")
	end

	casos["voo: não sai do mapa, do teto nem do chão"] = function()
		for _, d in { v(1, 1, 0), v(-1, -1, 0), v(0, 1, 1), v(0, -1, -1) } do
			local vel, pos = voar(PARADO, v(0, 180, 0), d, limites, 20)
			for _, eixo in { "x", "y", "z" } do
				local p = pos[eixo]
				esperar(p >= limites.min[eixo] - 1e-6 and p <= limites.max[eixo] + 1e-6, `saiu no eixo {eixo}: {p}`)
				if d[eixo] ~= 0 then
					esperar(perto(vel[eixo], 0), `ainda empurrando a borda no eixo {eixo}`)
				end
			end
		end
	end

	casos["voo: volta sozinho se estiver fora do mapa"] = function()
		local _, pos = voar(PARADO, v(limites.max.x + 50, 100, 0), PARADO, limites, 3)
		esperar(pos.x <= limites.max.x and pos.x > 0, `ficou em {pos.x}`)
	end

	casos["voo: os pontos de entrada ficam dentro dos limites"] = function()
		for n, p in Layout.gerar(ConfigCidade).spawns do
			for _, eixo in { "x", "y", "z" } do
				esperar(p[eixo] > limites.min[eixo] and p[eixo] < limites.max[eixo], `ponto {n} fora no eixo {eixo}`)
			end
		end
	end

	return casos
end
