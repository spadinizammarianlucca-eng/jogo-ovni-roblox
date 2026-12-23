--!strict
-- Reiniciar o OVNI: botão na tela e opção "Redefinir personagem" do menu do Roblox (M02).
-- O menu padrão só zera a vida no cliente, e com Server Authority isso não chega ao servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local pedido = ReplicatedStorage:WaitForChild("PedirReinicio") :: RemoteEvent

local function reiniciar()
	pedido:FireServer()
end

local tela = Instance.new("ScreenGui")
tela.Name = "Reiniciar"
tela.ResetOnSpawn = false

local botao = Instance.new("TextButton")
botao.Name = "Botao"
botao.Text = "Reiniciar"
botao.AnchorPoint = Vector2.new(0, 1)
botao.Position = UDim2.new(0, 16, 1, -16)
botao.Size = UDim2.fromOffset(120, 40)
botao.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
botao.BackgroundTransparency = 0.25
botao.TextColor3 = Color3.new(1, 1, 1)
botao.TextSize = 18
botao.Font = Enum.Font.GothamBold
-- Sem isto, depois de um clique a tecla Espaço poderia apertar o botão de novo.
botao.Selectable = false
botao.Parent = tela

local cantos = Instance.new("UICorner")
cantos.CornerRadius = UDim.new(0, 10)
cantos.Parent = botao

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
