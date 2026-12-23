--!strict
-- Entrada única da simulação (Server Authority, D-003).
-- Roda igual no servidor (que manda) e no cliente (que prevê). Os scripts Servidor e Cliente chamam iniciar().
-- Regras: aqui dentro nada de task.wait, os.clock ou math.random; estado que muda fica em propriedades
-- ou atributos do HumanoidRootPart, nunca em variáveis Luau.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local NOME_CONTROLES = "ControlesOVNI"

-- Cada grupo pode ter: Acoes (controles) e simularJogador(jogador, raiz, controles, dt).
local GRUPOS: { any } = {
	require(script.Voo),
	require(script.Poder),
	require(script.Tiro),
}

local Simulacao = {}

-- Os controles ficam dentro do Player: é assim que o Roblox manda o que foi apertado para o servidor.
local function criarControles(jogador: Player)
	if jogador:FindFirstChild(NOME_CONTROLES) then
		return
	end
	local contexto = Instance.new("InputContext")
	contexto.Name = NOME_CONTROLES
	for _, grupo in GRUPOS do
		for _, dados in grupo.Acoes or {} do
			local acao = Instance.new("InputAction")
			acao.Name = dados.nome
			acao.Type = dados.tipo
			for nome, propriedades in dados.teclas do
				local tecla = Instance.new("InputBinding")
				tecla.Name = nome
				for propriedade, valor in propriedades do
					(tecla :: any)[propriedade] = valor
				end
				tecla.Parent = acao
			end
			acao.Parent = contexto
		end
	end
	contexto.Parent = jogador
end

local function simular(dt: number)
	for _, jogador in Players:GetPlayers() do
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		local controles = jogador:FindFirstChild(NOME_CONTROLES)
		if not raiz or not controles then
			continue
		end
		-- No cliente, só simula o que ele prevê (normalmente o próprio OVNI).
		if RunService:GetPredictionStatus(raiz) == Enum.PredictionStatus.None then
			continue
		end
		for _, grupo in GRUPOS do
			grupo.simularJogador(jogador, raiz, controles, dt)
		end
	end
end

function Simulacao.iniciar()
	if RunService:IsServer() then
		Players.PlayerAdded:Connect(criarControles)
		for _, jogador in Players:GetPlayers() do
			criarControles(jogador)
		end
	end
	RunService:BindToSimulation(simular, Enum.StepFrequency.Hz60)
end

return Simulacao
