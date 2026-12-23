--!strict
-- Desenha os tiros das torres e a explosão do OVNI (M05). Não muda nada no jogo de verdade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ConfigDefesa = require(script.Parent.Parent.Config.Defesa)
local Pecas = require(script.Parent.Pecas)

local COR_TIRO = Color3.fromRGB(255, 120, 30)

local efeito = ReplicatedStorage:WaitForChild("EfeitoDefesa") :: RemoteEvent
local rodada = ReplicatedStorage:WaitForChild("Rodada")

local tiros: { [number]: { parte: Part, direcao: Vector3, resta: number } } = {}

local function apagar(id: number)
	local tiro = tiros[id]
	if tiro then
		tiro.parte:Destroy()
		tiros[id] = nil
	end
end

efeito.OnClientEvent:Connect(function(evento: string, id: number, ponto: Vector3, direcao: Vector3)
	if evento == "Disparo" then
		local parte = Pecas.brilho(Enum.PartType.Ball, Vector3.one * 5, COR_TIRO)
		parte.Position = ponto
		tiros[id] = { parte = parte, direcao = direcao, resta = ConfigDefesa.alcance * 1.5 + 50 }
	elseif evento == "Fim" then
		apagar(id)
		Pecas.explosao(ponto, 12, 0.25, COR_TIRO)
	end
end)

rodada:GetAttributeChangedSignal("Fase"):Connect(function()
	for id in tiros do
		apagar(id)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	for id, tiro in tiros do
		local passo = ConfigDefesa.velocidadeTiro * dt
		tiro.parte.Position += tiro.direcao * passo
		tiro.resta -= passo
		if tiro.resta <= 0 then
			apagar(id)
		end
	end
end)

local function vigiar(jogador: Player)
	local function aoNascer(personagem: Model)
		local humanoide = personagem:WaitForChild("Humanoid", 10) :: Humanoid?
		local raiz = personagem:WaitForChild("HumanoidRootPart", 10) :: BasePart?
		if not humanoide or not raiz then
			return
		end
		local explodiu = false
		humanoide.HealthChanged:Connect(function(vida)
			if vida <= 0 and not explodiu then
				explodiu = true
				Pecas.explosao(raiz.Position, 50, 0.8, Color3.fromRGB(255, 150, 40))
				Pecas.explosao(raiz.Position, 26, 0.5, Color3.fromRGB(255, 230, 120))
			end
		end)
	end
	jogador.CharacterAdded:Connect(aoNascer)
	if jogador.Character then
		aoNascer(jogador.Character)
	end
end
Players.PlayerAdded:Connect(vigiar)
for _, jogador in Players:GetPlayers() do
	task.spawn(vigiar, jogador)
end
