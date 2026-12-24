--!strict
-- Marcas em cima das naves, para saber de longe quem é amigo e quem é inimigo, e as explosões (M21).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = script.Parent.Parent
local Classes = require(Shared.Config.Classes)
local Equipes = require(Shared.Config.Equipes)
local Estilo = require(Shared.Interface.Estilo)
local Naves = require(script.Parent.Naves)
local Pecas = require(script.Parent.Pecas)
local Regras = require(Shared.Classes.Regras)

-- Quantos studs acima da nave fica a marca.
local ALTURA = 8

type Marca = { placa: Frame, seta: TextLabel, fundo: Frame, cheio: Frame, equipe: any }

local eu = Players.LocalPlayer
local efeito = ReplicatedStorage:WaitForChild("EfeitoBatalha") :: RemoteEvent
local marcas: { [BasePart]: Marca } = {}

local tela = Instance.new("ScreenGui")
tela.Name = "Marcas"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
-- Embaixo dos outros letreiros e botões.
tela.DisplayOrder = -1
tela.Parent = eu:WaitForChild("PlayerGui")

local function criar(nave: Naves.Nave, equipe: any): Marca
	local cor = Color3.fromRGB(table.unpack(equipe.cor))
	local placa = Instance.new("Frame")
	placa.Name = "Marca"
	placa.BackgroundTransparency = 1
	placa.AnchorPoint = Vector2.new(0.5, 1)
	placa.Visible = false
	placa.Size = UDim2.fromOffset(120, 44)

	local nome = Estilo.texto("Nome", if nave.jogador then nave.jogador.DisplayName else "", 14)
	nome.Size = UDim2.new(1, 0, 0, 16)
	nome.TextColor3 = cor
	nome.TextStrokeTransparency = 0.4
	nome.Parent = placa

	local seta = Estilo.texto("Seta", "▼", 18)
	seta.Position = UDim2.fromOffset(0, 24)
	seta.Size = UDim2.new(1, 0, 0, 18)
	seta.TextColor3 = cor
	seta.TextStrokeTransparency = 0.3
	seta.Parent = placa

	local fundo = Instance.new("Frame")
	fundo.Name = "Vida"
	fundo.AnchorPoint = Vector2.new(0.5, 0)
	fundo.Position = UDim2.new(0.5, 0, 0, 18)
	fundo.Size = UDim2.fromOffset(46, 6)
	fundo.BackgroundColor3 = Estilo.FUNDO
	fundo.BorderSizePixel = 0
	fundo.Parent = placa
	local cheio = Instance.new("Frame")
	cheio.Name = "Cheio"
	cheio.BackgroundColor3 = cor
	cheio.BorderSizePixel = 0
	cheio.Parent = fundo

	placa.Parent = tela
	return { placa = placa, seta = seta, fundo = fundo, cheio = cheio, equipe = equipe }
end

RunService.RenderStepped:Connect(function()
	local minhaEquipe = eu.Team and eu.Team:GetAttribute("Id")
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local agora = time()
	local vistas: { [BasePart]: boolean } = {}
	for _, nave in Naves.todas() do
		local classe = Regras.porId(Classes, nave.raiz:GetAttribute("Classe"))
		if not classe or nave.jogador == eu then
			continue
		end
		vistas[nave.raiz] = true
		local equipe = Regras.equipeDe(Equipes, classe)
		local marca = marcas[nave.raiz]
		if not marca then
			marca = criar(nave, equipe)
			marcas[nave.raiz] = marca
		end
		-- Uma nave invisível não pode ser entregue pela marca.
		local aparece = agora >= ((nave.raiz:GetAttribute("PoderAte") or 0) :: number)
		local lugar, naFrente = camera:WorldToViewportPoint(nave.raiz.Position + Vector3.yAxis * ALTURA)
		marca.placa.Visible = aparece and naFrente
		marca.placa.Position = UDim2.fromOffset(lugar.X, lugar.Y)
		-- O inimigo aparece com a vida e uma seta grande; o amigo, só com um ponto.
		local inimigo = equipe.id ~= minhaEquipe
		marca.fundo.Visible = inimigo
		marca.seta.Text = if inimigo then "▼" else "●"
		marca.seta.TextSize = if inimigo then 18 else 12
		marca.cheio.Size = UDim2.fromScale(math.clamp(nave.humanoide.Health / nave.humanoide.MaxHealth, 0, 1), 1)
	end
	for raiz, marca in marcas do
		if not vistas[raiz] then
			marca.placa:Destroy()
			marcas[raiz] = nil
		end
	end
end)

efeito.OnClientEvent:Connect(function(dados: any)
	if dados.caiu then
		Pecas.explosao(dados.ponto, 50, 0.8, Color3.fromRGB(255, 150, 40))
		Pecas.explosao(dados.ponto, 26, 0.5, Color3.fromRGB(255, 230, 120))
	end
end)

-- As naves do computador só existem no servidor: o cliente não tenta adivinhar o voo delas (D-003).
local pasta = workspace:WaitForChild("Naves")
local function naoPrever(coisa: Instance)
	if coisa:IsA("BasePart") then
		RunService:SetPredictionMode(coisa, Enum.PredictionMode.Off)
	end
end
pasta.DescendantAdded:Connect(naoPrever)
for _, coisa in pasta:GetDescendants() do
	naoPrever(coisa)
end
