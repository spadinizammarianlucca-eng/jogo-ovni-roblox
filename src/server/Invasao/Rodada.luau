--!strict
-- Relógio da rodada (M04): começa, termina, mostra o placar e recomeça.
-- O cliente lê os atributos Fase e TerminaEm de ReplicatedStorage.Rodada para desenhar a tela.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Alvos)
local ConfigInvasao = require(ReplicatedStorage.Shared.Config.Invasao)
local Progresso = require(script.Parent.Parent.Progresso)
local Regras = require(ReplicatedStorage.Shared.Invasao.Regras)
local Torres = require(script.Parent.Parent.Defesa.Torres)

local Rodada = {}

local function temJogador(): boolean
	for _, jogador in Players:GetPlayers() do
		if jogador.Character then
			return true
		end
	end
	return false
end

function Rodada.iniciar(cidade: Instance, renascerTodos: () -> ())
	local estado = Instance.new("Folder")
	estado.Name = "Rodada"
	estado:SetAttribute("Fase", "Esperando")
	estado:SetAttribute("TerminaEm", 0)
	estado:SetAttribute("Nivel", 1)
	estado.Parent = ReplicatedStorage
	Torres.iniciar(cidade, estado)

	local fase, terminaEm = "Esperando", 0
	RunService.Heartbeat:Connect(function()
		local agora = workspace:GetServerTimeNow()
		local nova, fim = Regras.proximaFase(fase, terminaEm, agora, temJogador(), Alvos.restantes(), ConfigInvasao)
		if not nova then
			return
		end
		local anterior = fase
		fase, terminaEm = nova, fim
		if nova == "Jogando" then
			Alvos.recomecar()
			Progresso.comecoDaRodada()
			Torres.comecar(agora)
			if anterior == "Placar" then
				-- Volta todo mundo para o céu: um prédio podia reaparecer em cima de um OVNI.
				renascerTodos()
			end
		end
		if nova ~= "Jogando" then
			Torres.parar()
		end
		if nova == "Placar" then
			Progresso.fimDaRodada()
		end
		Alvos.abrir(nova == "Jogando")
		estado:SetAttribute("TerminaEm", fim)
		estado:SetAttribute("Fase", nova)
	end)
end

return Rodada
