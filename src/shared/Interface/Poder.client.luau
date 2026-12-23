--!strict
-- Mostra o poder da classe e quanto falta para usar de novo (M03). Só lê; quem conta é a simulação.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Classes = require(script.Parent.Parent.Config.Classes)
local Estilo = require(script.Parent.Estilo)
local Regras = require(script.Parent.Parent.Classes.Regras)

local jogador = Players.LocalPlayer

local tela = Instance.new("ScreenGui")
tela.Name = "Poder"
tela.ResetOnSpawn = false
tela.Enabled = false

local caixa = Instance.new("Frame")
caixa.Name = "Caixa"
caixa.AnchorPoint = Vector2.new(0.5, 1)
caixa.Position = UDim2.new(0.5, 0, 1, -16)
caixa.Size = UDim2.fromOffset(290, 52)
caixa.BackgroundColor3 = Estilo.FUNDO
caixa.BackgroundTransparency = 0.25
caixa.ClipsDescendants = true
Estilo.arredondar(caixa, 10)
caixa.Parent = tela

local cheio = Instance.new("Frame")
cheio.Name = "Cheio"
cheio.BackgroundTransparency = 0.5
cheio.BorderSizePixel = 0
Estilo.arredondar(cheio, 10)
cheio.Parent = caixa

local rotulo = Estilo.texto("Texto", "", 18)
rotulo.Size = UDim2.fromScale(1, 1)
rotulo.Parent = caixa

tela.Parent = jogador:WaitForChild("PlayerGui")

RunService.RenderStepped:Connect(function()
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local classe = raiz and Regras.porId(Classes, raiz:GetAttribute("Classe"))
	tela.Enabled = classe ~= nil
	if not raiz or not classe then
		return
	end
	local agora = time()
	local poder = classe.poder
	local falta = math.max(0, ((raiz:GetAttribute("PoderProntoEm") or 0) :: number) - agora)
	local ativo = ((raiz:GetAttribute("PoderAte") or 0) :: number) - agora
	cheio.BackgroundColor3 = Color3.fromRGB(table.unpack(classe.cor))
	cheio.Size = UDim2.fromScale(math.clamp(1 - falta / poder.recarga, 0, 1), 1)
	if ativo > 0 then
		rotulo.Text = `{poder.nome}! {math.ceil(ativo)}s`
	elseif falta > 0 then
		rotulo.Text = `{poder.nome}: espere {math.ceil(falta)}s`
	else
		rotulo.Text = `Q - {poder.nome}`
	end
end)
