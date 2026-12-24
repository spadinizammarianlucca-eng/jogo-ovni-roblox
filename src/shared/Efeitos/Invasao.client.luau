--!strict
-- Desenha os tiros, a vida dos prédios e os desabamentos (M04). Não muda nada no jogo de verdade.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = script.Parent.Parent
local Classes = require(Shared.Config.Classes)
local Estilo = require(Shared.Interface.Estilo)
local Pecas = require(script.Parent.Pecas)
local Regras = require(Shared.Classes.Regras)

local SEGUNDOS_DA_BARRA = 2.5

local efeitoTiro = ReplicatedStorage:WaitForChild("EfeitoTiro") :: UnreliableRemoteEvent
local efeitoInvasao = ReplicatedStorage:WaitForChild("EfeitoInvasao") :: RemoteEvent
local efeitoBatalha = ReplicatedStorage:WaitForChild("EfeitoBatalha") :: RemoteEvent
local efeitoPedaco = ReplicatedStorage:WaitForChild("EfeitoPedaco") :: RemoteEvent

efeitoTiro.OnClientEvent:Connect(function(raiz: BasePart?, fim: Vector3, id: string, acertou: boolean)
	local classe = Regras.porId(Classes, id)
	-- Com streaming, um OVNI longe pode não existir neste cliente.
	if not raiz or not classe then
		return
	end
	local cor = Color3.fromRGB(table.unpack(classe.cor))
	local inicio = raiz.Position - Vector3.yAxis * 2
	local caminho = fim - inicio
	if caminho.Magnitude > 1 then
		local risco = Pecas.brilho(Enum.PartType.Block, Vector3.new(0.6, 0.6, caminho.Magnitude), cor)
		risco.CFrame = CFrame.lookAlong(inicio + caminho / 2, caminho)
		TweenService:Create(risco, TweenInfo.new(0.15), { Transparency = 1 }):Play()
		Debris:AddItem(risco, 0.15)
	end
	if acertou then
		local faisca = Pecas.brilho(Enum.PartType.Ball, Vector3.one * 2, cor)
		faisca.Position = fim
		TweenService:Create(faisca, TweenInfo.new(0.2), { Size = Vector3.one * 6, Transparency = 1 }):Play()
		Debris:AddItem(faisca, 0.2)
	end
end)

-- Letreiros desenhados na tela, por cima de um ponto do mapa. Somem sozinhos.
type Letreiro = { quadro: GuiObject, ponto: Vector3, sobe: number, nasceu: number, some: number }
local letreiros: { [any]: Letreiro } = {}

local tela = Instance.new("ScreenGui")
tela.Name = "Letreiros"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
tela.DisplayOrder = -1
tela.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function apagar(chave: any)
	local letreiro = letreiros[chave]
	if letreiro then
		letreiro.quadro:Destroy()
		letreiros[chave] = nil
	end
end

local function novoLetreiro(chave: any, quadro: GuiObject, ponto: Vector3, sobe: number, segundos: number)
	apagar(chave)
	quadro.AnchorPoint = Vector2.new(0.5, 1)
	quadro.Visible = false
	quadro.Parent = tela
	local agora = os.clock()
	letreiros[chave] = { quadro = quadro, ponto = ponto, sobe = sobe, nasceu = agora, some = agora + segundos }
end

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	local agora = os.clock()
	for chave, letreiro in letreiros do
		if agora >= letreiro.some or not camera then
			apagar(chave)
			continue
		end
		local lugar, naFrente = camera:WorldToViewportPoint(letreiro.ponto)
		local subiu = letreiro.sobe * (agora - letreiro.nasceu)
		letreiro.quadro.Visible = naFrente
		-- 24 pixels acima do ponto, para não cobrir a mira.
		letreiro.quadro.Position = UDim2.fromOffset(lugar.X, lugar.Y - 24 - subiu)
	end
end)

local function mostrarVida(predio: BasePart, ponto: Vector3, vida: number, vidaMax: number)
	local fundo = Instance.new("Frame")
	fundo.Name = "Vida"
	fundo.Size = UDim2.fromOffset(110, 14)
	fundo.BackgroundColor3 = Estilo.FUNDO
	Estilo.arredondar(fundo, 7)
	local parte = vida / vidaMax
	local cheio = Instance.new("Frame")
	cheio.Name = "Cheio"
	cheio.Size = UDim2.fromScale(parte, 1)
	cheio.BackgroundColor3 = Color3.fromRGB(255, 80, 70):Lerp(Color3.fromRGB(90, 230, 120), parte)
	Estilo.arredondar(cheio, 7)
	cheio.Parent = fundo
	novoLetreiro(predio, fundo, ponto, 0, SEGUNDOS_DA_BARRA)
end
local function desabar(predio: BasePart)
	-- O prédio de verdade já sumiu; quem afunda é uma cópia.
	local copia = predio:Clone()
	copia:ClearAllChildren()
	copia.Transparency = 0
	Pecas.soVisual(copia)
	local altura = copia.Size.Y
	local chao = copia.Position - Vector3.yAxis * altura / 2
	local tempo = Pecas.segundosDaQueda(altura)
	local queda = TweenInfo.new(tempo, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	TweenService:Create(copia, queda, { CFrame = Pecas.fimDaQueda(copia.CFrame, altura) }):Play()
	Debris:AddItem(copia, tempo)

	for n = 1, 8 do
		local angulo = n / 8 * math.pi * 2
		local poeira = Pecas.brilho(Enum.PartType.Ball, Vector3.one * 8, Color3.fromRGB(150, 145, 135))
		poeira.Material = Enum.Material.SmoothPlastic
		poeira.Transparency = 0.3
		poeira.Position = chao + Vector3.new(math.cos(angulo) * 16, 4, math.sin(angulo) * 16)
		TweenService:Create(poeira, TweenInfo.new(tempo + 0.5), { Size = Vector3.one * 34, Transparency = 1 }):Play()
		Debris:AddItem(poeira, tempo + 0.5)
	end
end

local function mostrarPontos(ponto: Vector3, pontos: number)
	local texto = Estilo.texto("Pontos", `+{pontos}`, 30)
	texto.Size = UDim2.fromOffset(120, 36)
	texto.TextColor3 = Color3.fromRGB(255, 220, 80)
	texto.TextStrokeTransparency = 0.3
	novoLetreiro({}, texto, ponto, 40, 1.2)
end
efeitoInvasao.OnClientEvent:Connect(function(jogador: Player?, ponto: Vector3, acertados: { any })
	for _, dados in acertados do
		local predio = dados.alvo
		-- Com streaming, um prédio longe pode não existir neste cliente.
		if typeof(predio) ~= "Instance" or not predio:IsA("BasePart") then
			continue
		end
		-- A bomba acerta vários prédios de uma vez: cada letreiro fica no prédio certo.
		local perto = predio:GetClosestPointOnSurface(ponto)
		if dados.caiu then
			apagar(predio)
			if predio:GetAttribute("Tipo") == "Torre" then
				local topo = predio.Position + Vector3.yAxis * predio.Size.Y / 2
				Pecas.explosao(topo, 40, 0.7, Color3.fromRGB(255, 150, 40))
				Pecas.explosao(predio.Position, 30, 0.9, Color3.fromRGB(150, 145, 135))
			else
				desabar(predio)
			end
			if jogador == Players.LocalPlayer then
				mostrarPontos(perto, dados.pontos)
			end
		else
			mostrarVida(predio, perto, dados.vida, dados.vidaMax)
		end
	end
end)

-- Numa nave, só quem acertou vê os pontos; a vida dela já aparece na marca (ver Batalha.client).
efeitoBatalha.OnClientEvent:Connect(function(dados: any)
	if dados.caiu and dados.autor == Players.LocalPlayer then
		mostrarPontos(dados.ponto, dados.pontos)
	end
end)

efeitoPedaco.OnClientEvent:Connect(function(ponto: Vector3, jogador: Player?, pontos: number)
	if jogador == Players.LocalPlayer then
		mostrarPontos(ponto, pontos)
	end
end)
