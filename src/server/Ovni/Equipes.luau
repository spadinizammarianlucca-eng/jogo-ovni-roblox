--!strict
-- As equipes no servidor (M20). Usa os Teams do Roblox: a lista de jogadores já mostra cada lado.
-- A equipe vem sempre da nave que o jogador está usando, nunca de um pedido do cliente.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local Classes = require(ReplicatedStorage.Shared.Config.Classes)
local ConfigEquipes = require(ReplicatedStorage.Shared.Config.Equipes)
local Regras = require(ReplicatedStorage.Shared.Classes.Regras)

assert(Regras.validarEquipes(ConfigEquipes, Classes))

local Equipes = {}

local times: { [string]: Team } = {}

function Equipes.iniciar()
	for _, equipe in ConfigEquipes do
		local time = Instance.new("Team")
		time.Name = equipe.nome
		time.TeamColor = BrickColor.new(equipe.corDoTime)
		time.AutoAssignable = false
		time:SetAttribute("Id", equipe.id)
		time.Parent = Teams
		times[equipe.id] = time
	end
end

function Equipes.entrar(jogador: Player, classe: any)
	jogador.Team = times[Regras.equipeDe(ConfigEquipes, classe).id]
end

-- Quem não ataca a cidade também não é atacado pelas torres.
function Equipes.atacaCidade(jogador: Player): boolean
	local equipe = jogador.Team and Regras.porId(ConfigEquipes, jogador.Team:GetAttribute("Id"))
	return equipe ~= nil and equipe.atacaCidade
end

return Equipes
