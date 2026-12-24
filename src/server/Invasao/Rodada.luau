--!strict
-- Relógio da rodada (M04, M21): começa, termina, diz quem venceu, mostra o placar e recomeça.
-- O cliente lê os atributos de ReplicatedStorage.Rodada para desenhar a tela:
--   Fase, TerminaEm, Nivel, Pontos<id da equipe>, Pedacos, Tecnologia e Vencedor (id da equipe; vazio = empate).
--   Os do cargueiro estão explicados em Batalha/Cargueiro, e os das naves-mãe em Batalha/NavesMae.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Alvos)
local Cargueiro = require(script.Parent.Parent.Batalha.Cargueiro)
local Combate = require(script.Parent.Parent.Batalha.Combate)
local ConfigBatalha = require(ReplicatedStorage.Shared.Config.Batalha)
local ConfigInvasao = require(ReplicatedStorage.Shared.Config.Invasao)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local NavesMae = require(script.Parent.Parent.Batalha.NavesMae)
local Pedacos = require(script.Parent.Parent.Batalha.Pedacos)
local Progresso = require(script.Parent.Parent.Progresso)
local Regras = require(ReplicatedStorage.Shared.Invasao.Regras)
local RegrasBatalha = require(ReplicatedStorage.Shared.Batalha.Regras)
local Robos = require(script.Parent.Parent.Batalha.Robos)
local Tecnologia = require(script.Parent.Parent.Batalha.Tecnologia)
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

-- De tempos em tempos, quem defende ganha pontos pelos prédios que continuam de pé.
local function premiarProtecao()
	local pontos = RegrasBatalha.pontosDaProtecao(ConfigBatalha, Alvos.restantes(), Alvos.total())
	for _, equipe in Equipes do
		if not equipe.atacaCidade then
			Combate.somarEquipe(equipe, pontos)
		end
	end
end

function Rodada.iniciar(cidade: Instance, renascerTodos: () -> ())
	local estado = Instance.new("Folder")
	estado.Name = "Rodada"
	estado:SetAttribute("Fase", "Esperando")
	estado:SetAttribute("TerminaEm", 0)
	estado:SetAttribute("Nivel", 1)
	estado:SetAttribute("Vencedor", "")
	Combate.iniciar(estado)
	Tecnologia.iniciar(estado)
	Pedacos.iniciar(cidade)
	Cargueiro.iniciar(cidade, estado)
	NavesMae.iniciar(cidade, estado)
	estado.Parent = ReplicatedStorage
	Torres.iniciar(cidade, estado)

	local fase, terminaEm, premiaEm = "Esperando", 0, 0
	RunService.Heartbeat:Connect(function()
		local agora = workspace:GetServerTimeNow()
		if fase == "Jogando" and agora >= premiaEm then
			premiaEm += ConfigBatalha.segundosProtecao
			premiarProtecao()
		end
		local nova, fim = Regras.proximaFase(fase, terminaEm, agora, temJogador(), Alvos.restantes(), ConfigInvasao)
		if not nova then
			return
		end
		local anterior = fase
		fase, terminaEm = nova, fim
		if nova == "Jogando" then
			premiaEm = agora + ConfigBatalha.segundosProtecao
			Alvos.recomecar()
			Combate.recomecar()
			Tecnologia.recomecar()
			Progresso.comecoDaRodada()
			Torres.comecar(agora)
			Robos.comecar()
			Cargueiro.comecar(agora, fim)
			NavesMae.comecar(agora, fim)
			if anterior == "Placar" then
				-- Volta todo mundo para o céu: um prédio podia reaparecer em cima de um OVNI.
				renascerTodos()
			end
		else
			Torres.parar()
			Cargueiro.parar()
			NavesMae.parar()
			Pedacos.limpar()
		end
		if nova == "Placar" then
			local vencedor = RegrasBatalha.vencedor(Equipes, Combate.pontos(), Alvos.restantes())
			estado:SetAttribute("Vencedor", vencedor or "")
			Progresso.fimDaRodada()
		elseif nova == "Esperando" then
			Robos.parar()
		end
		Combate.abrir(nova == "Jogando")
		estado:SetAttribute("TerminaEm", fim)
		estado:SetAttribute("Fase", nova)
	end)
end

return Rodada
