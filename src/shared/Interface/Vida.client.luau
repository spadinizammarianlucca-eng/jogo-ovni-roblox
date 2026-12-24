--!strict
-- Barra de vida do OVNI e avisos da defesa (M05). Só lê o que o servidor manda.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Equipes = require(script.Parent.Parent.Config.Equipes)
local Estilo = require(script.Parent.Estilo)
local Regras = require(script.Parent.Parent.Classes.Regras)

local VERMELHO = Color3.fromRGB(255, 80, 70)
local VERDE = Color3.fromRGB(90, 230, 120)
local SEGUNDOS_DO_AVISO = 3

local jogador = Players.LocalPlayer
local rodada = ReplicatedStorage:WaitForChild("Rodada")

local tela = Instance.new("ScreenGui")
tela.Name = "Vida"
tela.ResetOnSpawn = false
tela.Enabled = false

local caixa = Instance.new("Frame")
caixa.Name = "Caixa"
caixa.AnchorPoint = Vector2.new(0.5, 1)
caixa.Position = UDim2.new(0.5, 0, 1, -76)
caixa.Size = UDim2.fromOffset(290, 26)
caixa.BackgroundColor3 = Estilo.FUNDO
caixa.BackgroundTransparency = 0.25
Estilo.arredondar(caixa, 8)
caixa.Parent = tela

local cheio = Instance.new("Frame")
cheio.Name = "Cheio"
cheio.BackgroundTransparency = 0.3
cheio.BorderSizePixel = 0
Estilo.arredondar(cheio, 8)
cheio.Parent = caixa

local rotulo = Estilo.texto("Texto", "", 16)
rotulo.Size = UDim2.fromScale(1, 1)
rotulo.Parent = caixa

local aviso = Estilo.texto("Aviso", "", 28)
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 70)
aviso.Size = UDim2.new(1, -20, 0, 40)
aviso.TextColor3 = VERMELHO
aviso.TextStrokeTransparency = 0.3
aviso.Parent = tela

-- A borda da tela fica vermelha quando o OVNI leva um tiro.
local dor = Instance.new("Frame")
dor.Name = "Dor"
dor.Size = UDim2.fromScale(1, 1)
dor.BackgroundTransparency = 1
local borda = Instance.new("UIStroke")
borda.BorderStrokePosition = Enum.BorderStrokePosition.Inner
borda.Color = VERMELHO
borda.Thickness = 14
borda.Transparency = 1
borda.Parent = dor
dor.Parent = tela

tela.Parent = jogador:WaitForChild("PlayerGui")

-- A barra de vida padrão do Roblox ficaria repetida.
task.spawn(function()
	for _ = 1, 20 do
		if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Health, false) then
			return
		end
		task.wait(0.5)
	end
end)

local avisoAte = 0
rodada:GetAttributeChangedSignal("Nivel"):Connect(function()
	-- Só interessa a quem as torres atacam (M20).
	local equipe = jogador.Team and Regras.porId(Equipes, jogador.Team:GetAttribute("Id"))
	if ((rodada:GetAttribute("Nivel") or 1) :: number) > 1 and equipe and equipe.atacaCidade then
		avisoAte = os.clock() + SEGUNDOS_DO_AVISO
	end
end)

local ultimaVida = 0
RunService.RenderStepped:Connect(function(dt)
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	tela.Enabled = humanoide ~= nil and rodada:GetAttribute("Fase") ~= "Placar"
	if not humanoide then
		return
	end

	aviso.TextColor3 = VERMELHO
	local vida, vidaMax = humanoide.Health, humanoide.MaxHealth
	if vida < ultimaVida then
		borda.Transparency = 0.2
	end
	ultimaVida = vida
	borda.Transparency = math.min(1, borda.Transparency + dt * 2)

	local parte = math.clamp(vida / vidaMax, 0, 1)
	cheio.Size = UDim2.fromScale(parte, 1)
	cheio.BackgroundColor3 = VERMELHO:Lerp(VERDE, parte)
	rotulo.Text = `Vida: {math.ceil(vida)} / {vidaMax}`

	if vida <= 0 then
		local falta = ((jogador:GetAttribute("VoltaEm") or 0) :: number) - workspace:GetServerTimeNow()
		aviso.Text = `Sua nave explodiu! Voltando em {math.max(0, math.ceil(falta))}s`
	elseif os.clock() < avisoAte then
		aviso.Text = "Cuidado: mais torres!"
	elseif (personagem :: Model):FindFirstChildOfClass("ForceField") then
		aviso.Text = "Protegido"
		aviso.TextColor3 = VERDE
	else
		aviso.Text = ""
	end
end)
