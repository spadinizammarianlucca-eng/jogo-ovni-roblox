--!strict
-- Desenha os pedaços dos invasores (M22): saem da explosão, giram, brilham e piscam antes de sumir.
-- Quem pode pegar vê também uma marca na tela.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = script.Parent.Parent
local Classes = require(Shared.Config.Classes)
local Equipes = require(Shared.Config.Equipes)
local Estilo = require(Shared.Interface.Estilo)
local Pecas = require(script.Parent.Pecas)
local Regras = require(Shared.Classes.Regras)

-- Azul-claro: diferente do laranja dos invasores e do azul das marcas de amigo.
local COR = Color3.fromRGB(110, 255, 225)
local SEGUNDOS_PARA_ABRIR = 0.7
local SEGUNDOS_PISCANDO = 5

type Desenho = { partes: { { parte: BasePart, lugar: CFrame } }, marca: TextLabel, nasceu: number, giro: CFrame }

local eu = Players.LocalPlayer
local desenhos: { [BasePart]: Desenho } = {}

local tela = Instance.new("ScreenGui")
tela.Name = "MarcasPedacos"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
tela.DisplayOrder = -1
tela.Parent = eu:WaitForChild("PlayerGui")

local function criar(pedaco: BasePart)
	local classe = Regras.porId(Classes, pedaco:GetAttribute("Classe"))
	-- Nem toda classe tem a cor do casco anotada: sem ela, metal cinza.
	local metal = Color3.fromRGB(table.unpack(classe and classe.casco or { 120, 120, 130 }))
	local partes = {}
	local function placa(tamanho: Vector3, lugar: CFrame)
		local parte = Instance.new("WedgePart")
		parte.Size = tamanho
		parte.Color = metal
		parte.Material = Enum.Material.CorrodedMetal
		Pecas.soVisual(parte)
		table.insert(partes, { parte = parte, lugar = lugar })
	end
	placa(Vector3.new(0.8, 4, 5), CFrame.new(1.1, 0, 0) * CFrame.Angles(0.3, 0, 0.35))
	placa(Vector3.new(0.7, 3, 4), CFrame.new(-1.2, 0.5, 0.6) * CFrame.Angles(-0.7, 0.5, -0.3))
	local nucleo = Pecas.brilho(Enum.PartType.Ball, Vector3.one * 2.4, COR)
	table.insert(partes, { parte = nucleo, lugar = CFrame.identity })

	local marca = Estilo.texto("Pedaco", "◆", 20)
	marca.AnchorPoint = Vector2.new(0.5, 0.5)
	marca.Size = UDim2.fromOffset(30, 30)
	marca.TextColor3 = COR
	marca.TextStrokeTransparency = 0.3
	marca.Visible = false
	marca.Parent = tela

	desenhos[pedaco] = {
		partes = partes,
		marca = marca,
		nasceu = os.clock(),
		giro = CFrame.Angles(math.random() * 6, math.random() * 6, 0),
	}
end

local function apagar(pedaco: BasePart)
	local desenho = desenhos[pedaco]
	if desenho then
		for _, peca in desenho.partes do
			peca.parte:Destroy()
		end
		desenho.marca:Destroy()
		desenhos[pedaco] = nil
	end
end

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local equipe = eu.Team and Regras.porId(Equipes, eu.Team:GetAttribute("Id"))
	local possoPegar = equipe ~= nil and equipe.capturaPedacos
	local agora = os.clock()
	for pedaco, desenho in desenhos do
		local idade = agora - desenho.nasceu
		local abriu = 1 - (1 - math.min(1, idade / SEGUNDOS_PARA_ABRIR)) ^ 3
		local origem = (pedaco:GetAttribute("Origem") or pedaco.Position) :: Vector3
		local ponto = origem:Lerp(pedaco.Position, abriu) + Vector3.yAxis * math.sin(idade * 2)
		local centro = CFrame.new(ponto) * CFrame.Angles(0, idade * 1.6, idade * 0.7) * desenho.giro

		local falta = ((pedaco:GetAttribute("SomeEm") or 0) :: number) - workspace:GetServerTimeNow()
		local aparece = falta > SEGUNDOS_PISCANDO or math.floor(falta * 5) % 2 == 0
		for _, peca in desenho.partes do
			peca.parte.CFrame = centro * peca.lugar
			peca.parte.Transparency = if aparece then 0 else 1
		end

		local lugar, naFrente = camera:WorldToViewportPoint(ponto)
		desenho.marca.Visible = possoPegar and naFrente and aparece
		desenho.marca.Position = UDim2.fromOffset(lugar.X, lugar.Y - 24)
	end
end)

local pasta = workspace:WaitForChild("Pedacos")
local function aoChegar(coisa: Instance)
	if coisa:IsA("BasePart") and not desenhos[coisa] then
		criar(coisa)
	end
end
pasta.ChildAdded:Connect(aoChegar)
pasta.ChildRemoved:Connect(function(coisa)
	apagar(coisa :: BasePart)
end)
for _, coisa in pasta:GetChildren() do
	aoChegar(coisa)
end

local efeito = ReplicatedStorage:WaitForChild("EfeitoPedaco") :: RemoteEvent
efeito.OnClientEvent:Connect(function(ponto: Vector3)
	Pecas.explosao(ponto, 22, 0.45, COR)
end)
