--!strict
-- Faz cada jogador nascer como OVNI num dos pontos do céu, e renascer se for destruído (M02).
-- O nascimento automático está desligado no projeto: assim ninguém aparece antes de a cidade existir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Modelo = require(script.Parent.Modelo)

-- Espera mínima entre dois pedidos de reiniciar do mesmo jogador, em segundos.
local ESPERA_REINICIO = 2

local Entrada = {}

function Entrada.iniciar(pontos: { Vector3 })
	Modelo.criar().Parent = StarterPlayer

	-- O cliente só pede para reiniciar; quem faz é o servidor (ver Shared/Interface/Reiniciar).
	local pedido = Instance.new("RemoteEvent")
	pedido.Name = "PedirReinicio"
	pedido.Parent = ReplicatedStorage

	local proximo = 0
	local ultimoPedido: { [Player]: number } = {}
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
		local ok, erro = pcall(jogador.LoadCharacterAsync, jogador)
		if not ok and jogador.Parent then
			warn(`[OVNI] não consegui criar o OVNI de {jogador.Name}: {erro}`)
		end
	end

	local function aoEntrar(jogador: Player)
		jogador.CharacterAdded:Connect(function(personagem)
			aoNascer(jogador, personagem)
		end)
		nascer(jogador)
	end

	pedido.OnServerEvent:Connect(function(jogador)
		local agora = os.clock()
		if agora - (ultimoPedido[jogador] or -math.huge) < ESPERA_REINICIO then
			return
		end
		ultimoPedido[jogador] = agora
		nascer(jogador)
	end)
	Players.PlayerRemoving:Connect(function(jogador)
		ultimoPedido[jogador] = nil
	end)
	Players.PlayerAdded:Connect(aoEntrar)
	for _, jogador in Players:GetPlayers() do
		task.spawn(aoEntrar, jogador)
	end
end

return Entrada
