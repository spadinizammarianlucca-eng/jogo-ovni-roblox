--!strict
-- Desenha o cargueiro dos invasores (M23): warp, lasers contínuos e portões. Não muda nada no jogo de verdade.
-- Tudo sai dos atributos da pasta Rodada (ver server/Batalha/Cargueiro), então quem entra no meio também vê.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = script.Parent.Parent
local Config = require(Shared.Config.Cargueiro)
local Estilo = require(Shared.Interface.Estilo)
local Pecas = require(script.Parent.Pecas)
local Regras = require(Shared.Batalha.Cargueiro)

local E = Config.escala
local LARANJA = Color3.fromRGB(255, 90, 25)
local CLARO = Color3.fromRGB(255, 225, 190)
local CASCO = Color3.fromRGB(110, 116, 126)
local ACO = Color3.fromRGB(150, 156, 166)

-- lugar e tamanho já na escala grande. porta: lado para onde ela abre.
type Peca = { parte: BasePart, tamanho: Vector3, lugar: CFrame, porta: number? }
type Laser = { fora: Part, dentro: Part, bola: Part, carga: Part, fim: Vector3? }

local rodada = ReplicatedStorage:WaitForChild("Rodada")
local pecas: { Peca } = {}
local lasers: { Laser } = {}
local esticado = 1
local ultimaFase = ""

-- Uma placa que diz onde ele está, mesmo quando o jogador olha para o outro lado.
local tela = Instance.new("ScreenGui")
tela.Name = "MarcaCargueiro"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
tela.DisplayOrder = -1
tela.Enabled = false
local placa = Estilo.texto("Placa", "", 20)
placa.AnchorPoint = Vector2.new(0.5, 0.5)
placa.Size = UDim2.fromOffset(180, 26)
placa.TextColor3 = LARANJA
placa.TextStrokeTransparency = 0.3
placa.Parent = tela
tela.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function mostrarPlaca(ponto: Vector3)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local tamanho = camera.ViewportSize
	local lugar, naTela = camera:WorldToViewportPoint(ponto)
	if naTela and lugar.Y > 200 then
		placa.Text = "▼ CARGUEIRO"
		placa.Position = UDim2.fromOffset(lugar.X, lugar.Y)
		return
	end
	-- Fora da tela: fica na borda, do lado para onde é preciso virar.
	local relativo = camera.CFrame:PointToObjectSpace(ponto)
	if naTela or (relativo.Z < 0 and math.abs(relativo.X) < -relativo.Z * 0.6) then
		placa.Text = "▲ CARGUEIRO"
		placa.Position = UDim2.fromOffset(math.clamp(lugar.X, 110, tamanho.X - 110), 240)
	else
		local direita = relativo.X > 0
		placa.Text = if direita then "CARGUEIRO ▶" else "◀ CARGUEIRO"
		placa.Position = UDim2.fromOffset(if direita then tamanho.X - 110 else 110, tamanho.Y * 0.4)
	end
end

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
	local modelos = ReplicatedStorage:FindFirstChild("Ovnis")
	local modelo = modelos and modelos:FindFirstChild(Config.classe)
	if not modelo then
		return false
	end
	for _, original in modelo:GetChildren() do
		if original:IsA("BasePart") then
			local lugar = original.CFrame
			juntar(original:Clone(), original.Size * E, lugar.Rotation + lugar.Position * E)
		end
	end
	for _, medida in Config.portoes do
		local x, y, z = medida[1], medida[2], medida[3]
		bloco(Vector3.new(3.4, 1.5, 7), CFrame.new(x, y - 0.8, z), CASCO, "Casco")
		bloco(Vector3.new(2.8, 0.1, 6.4), CFrame.new(x, y - 0.04, z), LARANJA)
		for _, lado in { -1, 1 } do
			-- O lugar da porta é a dobradiça.
			local dobradica = CFrame.new(x + lado * 1.5, y + 0.1, z)
			bloco(Vector3.new(1.48, 0.22, 6.6), dobradica, ACO, "Aco", lado)
		end
	end
	for n in Config.canhoes do
		lasers[n] = {
			fora = Pecas.brilho(Enum.PartType.Cylinder, Vector3.one, LARANJA),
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
	tela.Enabled = false
end

local ESCONDIDO = CFrame.new(0, -5000, 0)

local function desenharLaser(n: number, laser: Laser, lugar: CFrame, fase: string, t: number, dt: number)
	local boca = lugar * (Vector3.new(table.unpack(Config.canhoes[n])) * E)
	local agora = os.clock()
	-- Uma bola de energia cresce na boca antes de disparar.
	local carga = if fase == "Canhoes" then math.min(1, t / Config.carregar) else 0
	laser.carga.CFrame = if carga > 0 then CFrame.new(boca) else ESCONDIDO
	laser.carga.Size = Vector3.one * math.max(0.1, carga * (9 + 2 * math.sin(agora * 40 + n)))

	local alvo = rodada:GetAttribute(`Laser{n}`) :: Vector3?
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

RunService.RenderStepped:Connect(function(dt)
	local fase = (rodada:GetAttribute("CargueiroFase") or "") :: string
	if fase == "" then
		if #pecas > 0 then
			desmontar()
		end
		ultimaFase = ""
		return
	end
	if #pecas == 0 and not montar() then
		return
	end
	local lugar = rodada:GetAttribute("CargueiroLugar") :: CFrame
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
		Pecas.explosao(lugar.Position, 330, 0.6, LARANJA)
	elseif agoraFase == "Partindo" and not parado and ultimaFase ~= "Disparou" then
		ultimaFase = "Disparou"
		Pecas.explosao((lugar * CFrame.new(0, 0, 60)).Position, 330, 0.7, LARANJA)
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
	tela.Enabled = agoraFase ~= "Partindo"
	mostrarPlaca((centro * CFrame.new(0, 9 * E, 0)).Position)
	for n, laser in lasers do
		desenharLaser(n, laser, centro, agoraFase, t, dt)
	end
end)
