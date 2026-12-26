--!strict
-- Desenha os cargueiros das duas equipes (M23, M27): warp, lasers contínuos e portões. Não muda nada no jogo de verdade.
-- Tudo sai dos atributos da pasta Rodada (ver server/Batalha/Cargueiro), então quem entra no meio também vê.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = script.Parent.Parent
local Config = require(Shared.Config.Cargueiro)
local Equipes = require(Shared.Config.Equipes)
local Gigante = require(script.Parent.Gigante)
local Pecas = require(script.Parent.Pecas)
local Regras = require(Shared.Batalha.Cargueiro)

local BRANCO = Color3.new(1, 1, 1)
local CASCO = Color3.fromRGB(110, 116, 126)
local ACO = Color3.fromRGB(150, 156, 166)

-- lugar e tamanho já na escala grande. porta: lado para onde ela abre.
type Peca = { parte: BasePart, tamanho: Vector3, lugar: CFrame, porta: number? }
type Laser = { fora: Part, dentro: Part, bola: Part, carga: Part, fim: Vector3? }

local jogador = Players.LocalPlayer
local rodada = ReplicatedStorage:WaitForChild("Rodada")
local ESCONDIDO = CFrame.new(0, -5000, 0)

-- Um cargueiro. Devolve a função que desenha cada quadro.
local function criar(equipe: any, desce: number): (fase: string, dt: number) -> ()
	local dados = Config.naves[equipe.id]
	local E: number = dados.escala
	local COR = Color3.fromRGB(table.unpack(equipe.cor))
	local CLARO = COR:Lerp(BRANCO, 0.75)
	local pecas: { Peca } = {}
	local lasers: { Laser } = {}
	local esticado = 1
	local ultimaFase = ""
	local placa = Gigante.placa(`MarcaCargueiro{equipe.id}`, COR, desce)

	local function juntar(parte: BasePart, tamanho: Vector3, lugar: CFrame, porta: number?)
		parte.Size = tamanho
		Pecas.soVisual(parte)
		table.insert(pecas, { parte = parte, tamanho = tamanho, lugar = lugar, porta = porta })
	end

	local function bloco(tamanho: Vector3, lugar: CFrame, cor: Color3, gasto: string?, porta: number?)
		local parte = Instance.new("Part")
		parte.Color = cor
		parte.Material = if gasto then Enum.Material.Metal else Enum.Material.Neon
		parte.MaterialVariant = gasto or ""
		juntar(parte, tamanho * E, lugar.Rotation + lugar.Position * E, porta)
	end

	local function montar(): boolean
		local partes = Gigante.montar(dados.modelo, E)
		if not partes then
			return false
		end
		for _, peca in partes do
			table.insert(pecas, peca)
		end
		for _, medida in dados.portoes do
			local x, y, z = medida[1], medida[2], medida[3]
			bloco(Vector3.new(3.4, 1.5, 7), CFrame.new(x, y - 0.8, z), CASCO, "Casco")
			bloco(Vector3.new(2.8, 0.1, 6.4), CFrame.new(x, y - 0.04, z), COR)
			for _, lado in { -1, 1 } do
				-- O lugar da porta é a dobradiça.
				local dobradica = CFrame.new(x + lado * 1.5, y + 0.1, z)
				bloco(Vector3.new(1.48, 0.22, 6.6), dobradica, ACO, "Aco", lado)
			end
		end
		for n in dados.canhoes do
			lasers[n] = {
				fora = Pecas.brilho(Enum.PartType.Cylinder, Vector3.one, COR),
				dentro = Pecas.brilho(Enum.PartType.Cylinder, Vector3.one, CLARO),
				bola = Pecas.brilho(Enum.PartType.Ball, Vector3.one, CLARO),
				carga = Pecas.brilho(Enum.PartType.Ball, Vector3.one, CLARO),
			}
			lasers[n].fora.Transparency = 0.35
		end
		return true
	end

	local function desmontar()
		for _, peca in pecas do
			peca.parte:Destroy()
		end
		for _, laser in lasers do
			for _, parte in { laser.fora, laser.dentro, laser.bola, laser.carga } do
				parte:Destroy()
			end
		end
		table.clear(pecas)
		table.clear(lasers)
		esticado = 1
		placa.esconder()
	end

	local function desenharLaser(n: number, laser: Laser, lugar: CFrame, fase: string, t: number, dt: number)
		local boca = lugar * (Vector3.new(table.unpack(dados.canhoes[n])) * E)
		local agora = os.clock()
		-- Uma bola de energia cresce na boca antes de disparar.
		local carga = if fase == "Canhoes" then math.min(1, t / Config.carregar) else 0
		laser.carga.CFrame = if carga > 0 then CFrame.new(boca) else ESCONDIDO
		laser.carga.Size = Vector3.one * math.max(0.1, carga * (9 + 2 * math.sin(agora * 40 + n)))

		local alvo = rodada:GetAttribute(`Laser{equipe.id}{n}`) :: Vector3?
		if not alvo then
			laser.fim = nil
			laser.fora.CFrame, laser.dentro.CFrame, laser.bola.CFrame = ESCONDIDO, ESCONDIDO, ESCONDIDO
			return
		end
		-- O servidor avisa 10 vezes por segundo; entre um aviso e outro o laser desliza.
		local fim = if laser.fim then laser.fim:Lerp(alvo, 1 - math.exp(-14 * dt)) else alvo
		laser.fim = fim
		local caminho = fim - boca
		local meio = CFrame.lookAlong(boca + caminho / 2, caminho) * CFrame.Angles(0, math.pi / 2, 0)
		local treme = 1 + 0.15 * math.sin(agora * 55 + n * 2)
		laser.fora.Size = Vector3.new(caminho.Magnitude, 6 * treme, 6 * treme)
		laser.dentro.Size = Vector3.new(caminho.Magnitude, 2.6, 2.6)
		laser.fora.CFrame, laser.dentro.CFrame = meio, meio
		laser.bola.Size = Vector3.one * 13 * treme
		laser.bola.CFrame = CFrame.new(fim)
	end

	return function(fase: string, dt: number)
		if fase == "" then
			if #pecas > 0 then
				desmontar()
			end
			ultimaFase = ""
			return
		end
		if #pecas == 0 and ultimaFase ~= "Fim" and not montar() then
			return
		end
		local lugar = rodada:GetAttribute(`CargueiroLugar{equipe.id}`) :: CFrame
		local idade = workspace:GetServerTimeNow() - ((rodada:GetAttribute("CargueiroDesde") or 0) :: number)
		local agoraFase, t = Regras.fase(Config, idade)
		if not agoraFase then
			-- Já foi embora: falta só o servidor avisar.
			if ultimaFase ~= "Fim" then
				ultimaFase = "Fim"
				desmontar()
				Pecas.explosao((lugar * CFrame.new(0, 0, -900)).Position, 500, 0.6, CLARO)
			end
			return
		end
		if ultimaFase == "Fim" then
			return
		end

		local longe, estica = Regras.warp(Config, agoraFase, t)
		-- Um clarão quando freia e outro quando dispara.
		local parado = estica <= 1.01
		if agoraFase == "Chegando" and parado and ultimaFase ~= "Parou" then
			ultimaFase = "Parou"
			Pecas.explosao(lugar.Position, 330, 0.6, COR)
		elseif agoraFase == "Partindo" and not parado and ultimaFase ~= "Disparou" then
			ultimaFase = "Disparou"
			Pecas.explosao((lugar * CFrame.new(0, 0, 60)).Position, 330, 0.7, COR)
		end

		-- Flutua de leve enquanto está parado.
		local balanco = if agoraFase == "Canhoes" or agoraFase == "Portoes" then math.sin(idade * 0.9) * 2 else 0
		local centro = lugar * CFrame.new(0, balanco, -longe)
		local aberto = if agoraFase == "Portoes" then Regras.abertura(Config, t) else 0
		local mudou = math.abs(estica - esticado) > 1e-3
		esticado = estica
		local esticar = Vector3.new(1, 1, estica)
		for _, peca in pecas do
			if mudou then
				peca.parte.Size = peca.tamanho * esticar
			end
			local onde = peca.lugar.Rotation + peca.lugar.Position * esticar
			if peca.porta then
				-- Fechada, a porta cobre metade do buraco; aberta, fica de pé para fora.
				onde *= CFrame.Angles(0, 0, -peca.porta * math.rad(110) * aberto) * CFrame.new(
					-peca.porta * peca.tamanho.X / 2,
					0,
					0
				)
			end
			peca.parte.CFrame = centro * onde
		end
		if agoraFase == "Partindo" then
			placa.esconder()
		else
			local nosso = jogador.Team ~= nil and jogador.Team:GetAttribute("Id") == equipe.id
			local titulo = if nosso then "NOSSO CARGUEIRO" else "CARGUEIRO INIMIGO"
			placa.mostrar(titulo, (centro * CFrame.new(0, 72, 0)).Position)
		end
		for n, laser in lasers do
			desenharLaser(n, laser, centro, agoraFase, t, dt)
		end
	end
end

local desenhar = {}
for n, equipe in Equipes do
	desenhar[n] = criar(equipe, (n - 1) * 28)
end

RunService.RenderStepped:Connect(function(dt)
	local fase = (rodada:GetAttribute("CargueiroFase") or "") :: string
	for _, um in desenhar do
		um(fase, dt)
	end
end)
