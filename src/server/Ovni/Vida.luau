--!strict
-- Vida das naves (M05, M21): dano, recuperação, proteção ao nascer e explosão. Só o servidor mexe aqui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ConfigDefesa = require(ReplicatedStorage.Shared.Config.Defesa)
local Modelo = require(script.Parent.Modelo)
local Naves = require(script.Parent.Parent.Batalha.Naves)
local Regras = require(ReplicatedStorage.Shared.Defesa.Regras)
local RegrasInvasao = require(ReplicatedStorage.Shared.Invasao.Regras)

local Vida = {}

-- Quanto da vida o próximo OVNI vai ter (0 a 1) e se nasce protegido.
local proxima: { [Player]: { parte: number, proteger: boolean } } = {}
local ultimoDano: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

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

function Vida.preparar(personagem: Model, humanoide: Humanoid, vidaMax: number, parte: number, proteger: boolean)
	humanoide.MaxHealth = vidaMax
	humanoide.Health = math.max(1, vidaMax * parte)
	if proteger then
		local escudo = Instance.new("ForceField")
		escudo.Parent = personagem
		task.delay(ConfigDefesa.tempoProtegido, escudo.Destroy, escudo)
	end
end

function Vida.aoNascer(jogador: Player, personagem: Model, humanoide: Humanoid, vidaMax: number)
	local dados = proxima[jogador] or { parte = 1, proteger = true }
	Vida.preparar(personagem, humanoide, vidaMax, dados.parte, dados.proteger)
end

-- Devolve se machucou e se a nave caiu agora. Quem chama é o módulo Combate, que confere as equipes.
function Vida.danificar(personagem: Model, humanoide: Humanoid, dano: number): (boolean, boolean)
	if humanoide.Health <= 0 or personagem:FindFirstChildOfClass("ForceField") then
		return false, false
	end
	ultimoDano[personagem] = os.clock()
	local vida, caiu = RegrasInvasao.danificar(humanoide.Health, dano)
	humanoide.Health = vida
	return true, caiu
end

-- Para o OVNI e tira ele da tela. Sem a classe, a simulação não voa, não atira e não usa poder.
function Vida.explodir(personagem: Model)
	local raiz = personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raiz then
		raiz:SetAttribute("Classe", nil)
		raiz.Anchored = true
		raiz.CanCollide = false
	end
	Modelo.despir(personagem)
end

function Vida.iniciar()
	Players.PlayerRemoving:Connect(function(jogador)
		proxima[jogador] = nil
	end)
	RunService.Heartbeat:Connect(function(dt)
		local agora = os.clock()
		for _, nave in Naves.vivas() do
			local humanoide = nave.humanoide
			local vida = humanoide.Health
			local semDano = agora - (ultimoDano[nave.personagem] or -math.huge)
			local nova = Regras.recuperar(vida, humanoide.MaxHealth, semDano, dt, ConfigDefesa)
			if nova ~= vida then
				humanoide.Health = nova
			end
		end
	end)
end

return Vida
