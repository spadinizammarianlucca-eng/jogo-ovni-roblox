--!strict
-- Reiniciar o OVNI: botão na tela e opção "Redefinir personagem" do menu do Roblox (M02).
-- O menu padrão só zera a vida no cliente, e com Server Authority isso não chega ao servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Estilo = require(script.Parent.Estilo)

local pedido = ReplicatedStorage:WaitForChild("PedirReinicio") :: RemoteEvent

local function reiniciar()
	pedido:FireServer()
end

local tela = Instance.new("ScreenGui")
tela.Name = "Reiniciar"
tela.ResetOnSpawn = false

local botao = Estilo.botao("Botao", "Reiniciar")
botao.AnchorPoint = Vector2.new(0, 1)
botao.Position = UDim2.new(0, 16, 1, -16)
botao.Size = UDim2.fromOffset(120, 40)
botao.Parent = tela

botao.Activated:Connect(reiniciar)
tela.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local doMenu = Instance.new("BindableEvent")
doMenu.Event:Connect(reiniciar)
-- O menu do Roblox pode demorar para carregar; até lá, SetCore dá erro.
for _ = 1, 20 do
	if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", doMenu) then
		break
	end
	task.wait(0.5)
end
