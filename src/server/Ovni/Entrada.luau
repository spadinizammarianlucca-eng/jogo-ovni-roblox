--!strict
-- Faz cada jogador nascer como OVNI num dos pontos do céu, e renascer se for destruído (M02).
-- O nascimento automático está desligado no projeto: assim ninguém aparece antes de a cidade existir.

local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")

local Modelo = require(script.Parent.Modelo)

local Entrada = {}

function Entrada.iniciar(pontos: { Vector3 })
	Modelo.criar().Parent = StarterPlayer

	local proximo = 0
	local nascer: (Player) -> ()

	local function aoNascer(jogador: Player, personagem: Model)
		proximo = proximo % #pontos + 1
		local ponto = pontos[proximo]
		-- Nasce virado para o centro da cidade.
		personagem:PivotTo(CFrame.lookAt(ponto, Vector3.new(0, ponto.Y, 0)))
		local humanoide = personagem:WaitForChild("Humanoid") :: Humanoid
		-- O evento Died não dispara com EvaluateStateMachine desligado, então olhamos a vida.
		local destruido = false
		humanoide.HealthChanged:Connect(function(vida)
			if vida > 0 or destruido then
				return
			end
			destruido = true
			task.wait(Players.RespawnTime)
			if jogador.Parent and jogador.Character == personagem then
				nascer(jogador)
			end
		end)
	end

	function nascer(jogador: Player)
		jogador:LoadCharacterAsync()
	end

	local function aoEntrar(jogador: Player)
		jogador.CharacterAdded:Connect(function(personagem)
			aoNascer(jogador, personagem)
		end)
		nascer(jogador)
	end

	Players.PlayerAdded:Connect(aoEntrar)
	for _, jogador in Players:GetPlayers() do
		task.spawn(aoEntrar, jogador)
	end
end

return Entrada
