--!strict
-- Vida do OVNI (M05): dano, recuperação, proteção ao nascer e explosão. Só o servidor mexe aqui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ConfigDefesa = require(ReplicatedStorage.Shared.Config.Defesa)
local Regras = require(ReplicatedStorage.Shared.Defesa.Regras)

local Vida = {}

-- Quanto da vida o próximo OVNI vai ter (0 a 1) e se nasce protegido.
local proxima: { [Player]: { parte: number, proteger: boolean } } = {}
local ultimoDano: { [Player]: number } = {}

local function humanoideDe(jogador: Player): Humanoid?
	return jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
end

function Vida.destruido(jogador: Player): boolean
	local humanoide = humanoideDe(jogador)
	return humanoide ~= nil and humanoide.Health <= 0
end

-- Chamado antes de trocar o personagem. Sem "inteiro", a vida perdida continua perdida:
-- os botões de reiniciar e trocar não podem servir para se curar.
function Vida.guardar(jogador: Player, inteiro: boolean)
	local humanoide = humanoideDe(jogador)
	if inteiro or not humanoide then
		proxima[jogador] = { parte = 1, proteger = true }
	else
		proxima[jogador] = { parte = humanoide.Health / humanoide.MaxHealth, proteger = false }
	end
end

function Vida.aoNascer(jogador: Player, personagem: Model, humanoide: Humanoid, vidaMax: number)
	local dados = proxima[jogador] or { parte = 1, proteger = true }
	humanoide.MaxHealth = vidaMax
	humanoide.Health = math.max(1, vidaMax * dados.parte)
	if dados.proteger then
		local escudo = Instance.new("ForceField")
		escudo.Parent = personagem
		task.delay(ConfigDefesa.tempoProtegido, escudo.Destroy, escudo)
	end
end

function Vida.danificar(jogador: Player, dano: number)
	local personagem = jogador.Character
	local humanoide = humanoideDe(jogador)
	if not personagem or not humanoide or humanoide.Health <= 0 then
		return
	end
	if personagem:FindFirstChildOfClass("ForceField") then
		return
	end
	ultimoDano[jogador] = os.clock()
	humanoide.Health = math.max(0, humanoide.Health - dano)
end

-- Para o OVNI e tira ele da tela. Sem a classe, a simulação não voa, não atira e não usa poder.
function Vida.explodir(personagem: Model)
	local raiz = personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raiz then
		raiz:SetAttribute("Classe", nil)
		raiz.Anchored = true
		raiz.CanCollide = false
	end
	for _, nome in { "Disco", "Luz", "Cupula" } do
		local enfeite = personagem:FindFirstChild(nome)
		if enfeite then
			enfeite:Destroy()
		end
	end
end

function Vida.iniciar()
	Players.PlayerRemoving:Connect(function(jogador)
		proxima[jogador] = nil
		ultimoDano[jogador] = nil
	end)
	RunService.Heartbeat:Connect(function(dt)
		local agora = os.clock()
		for _, jogador in Players:GetPlayers() do
			local humanoide = humanoideDe(jogador)
			if humanoide then
				local vida = humanoide.Health
				local semDano = agora - (ultimoDano[jogador] or -math.huge)
				local nova = Regras.recuperar(vida, humanoide.MaxHealth, semDano, dt, ConfigDefesa)
				if nova ~= vida then
					humanoide.Health = nova
				end
			end
		end
	end)
end

return Vida
