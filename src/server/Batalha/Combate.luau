--!strict
-- Dano entre as naves e pontos dos jogadores e das equipes (M21). Só o servidor mexe aqui.
-- O cliente recebe avisos pelo RemoteEvent EfeitoBatalha e lê os pontos das equipes na pasta Rodada.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigBatalha = require(ReplicatedStorage.Shared.Config.Batalha)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local Naves = require(script.Parent.Naves)
local Regras = require(ReplicatedStorage.Shared.Batalha.Regras)
local Tecnologia = require(script.Parent.Tecnologia)
local Vida = require(script.Parent.Parent.Ovni.Vida)

assert(Regras.validar(ConfigBatalha))

local Combate = {}

local efeito = Instance.new("RemoteEvent")
efeito.Name = "EfeitoBatalha"
efeito.Parent = ReplicatedStorage

local pontos: { [string]: number } = {}
local placar: Instance? = nil
local aberto = false
local avisarQueda: ((nave: Naves.Nave) -> ())? = nil

local function zerar(jogador: Player)
	jogador:SetAttribute("Pontos", 0)
	jogador:SetAttribute("Predios", 0)
end

local function tabela(v: Vector3): Regras.Vetor
	return { x = v.X, y = v.Y, z = v.Z }
end

-- estado: a pasta Rodada, onde os clientes leem os pontos de cada equipe.
function Combate.iniciar(estado: Instance)
	placar = estado
	Combate.recomecar()
	Players.PlayerAdded:Connect(zerar)
end

function Combate.recomecar()
	for _, equipe in Equipes do
		pontos[equipe.id] = 0
		Combate.somarEquipe(equipe, 0)
	end
	for _, jogador in Players:GetPlayers() do
		zerar(jogador)
	end
end

-- Fora da rodada ninguém se machuca nem ganha pontos.
function Combate.abrir(valor: boolean)
	aberto = valor
end

function Combate.aberto(): boolean
	return aberto
end

function Combate.pontos(): { [string]: number }
	return pontos
end

function Combate.somarEquipe(equipe: any, valor: number)
	pontos[equipe.id] += valor
	if placar then
		placar:SetAttribute(`Pontos{equipe.id}`, pontos[equipe.id])
	end
end

-- Quem quer saber quando uma nave cai (ver Pedacos).
function Combate.aoCair(fn: (nave: Naves.Nave) -> ())
	avisarQueda = fn
end

-- Pontos para a equipe e, se foi um jogador, para ele também. derrubou: conta no "destruiu" do placar.
function Combate.premiar(autor: Naves.Autor, valor: number, derrubou: boolean)
	Combate.somarEquipe(autor.equipe, valor)
	local jogador = autor.jogador
	if jogador and jogador.Parent then
		jogador:SetAttribute("Pontos", ((jogador:GetAttribute("Pontos") or 0) :: number) + valor)
		if derrubou then
			jogador:SetAttribute("Predios", ((jogador:GetAttribute("Predios") or 0) :: number) + 1)
		end
	end
end

-- Quanto do dano normal vale: a tecnologia capturada aumenta, e as naves do computador tiram só uma parte.
function Combate.forca(autor: Naves.Autor, emNave: boolean): number
	local tecnologia = Tecnologia.dano(autor.equipe)
	if autor.jogador then
		return tecnologia
	end
	return tecnologia * (autor.forca or 1) * if emNave then ConfigBatalha.robo.dano else ConfigBatalha.robo.danoPredio
end

function Combate.ferir(alvo: Naves.Nave, dano: number, autor: Naves.Autor, ponto: Vector3)
	if not aberto or alvo.equipe == autor.equipe then
		return
	end
	local machucou, caiu = Vida.danificar(alvo.personagem, alvo.humanoide, dano)
	if not machucou then
		return
	end
	local valor = 0
	if caiu then
		valor = alvo.pontos or Regras.pontosDaNave(ConfigBatalha, alvo.humanoide.MaxHealth)
		Combate.premiar(autor, valor, true)
		if avisarQueda and not alvo.raio then
			avisarQueda(alvo)
		end
	end
	efeito:FireAllClients({
		autor = autor.jogador,
		raiz = alvo.raiz,
		ponto = if caiu then alvo.raiz.Position else ponto,
		vida = alvo.humanoide.Health,
		vidaMax = alvo.humanoide.MaxHealth,
		caiu = caiu,
		pontos = valor,
	})
end

-- A primeira das naves no caminho de um tiro, e o ponto em que ele passa mais perto do centro dela.
function Combate.noCaminho(
	naves: { Naves.Nave },
	origem: Vector3,
	caminho: Vector3,
	ajuda: number?,
	raio: number?
): (Naves.Nave?, Vector3)
	local alcance = caminho.Magnitude
	if alcance < 1e-4 then
		return nil, origem
	end
	local centros, raios = {}, {}
	for n, nave in naves do
		centros[n] = tabela(nave.raiz.Position)
		raios[n] = nave.raio or raio or ConfigBatalha.raioNave
	end
	local direcao = caminho / alcance
	local n, distancia = Regras.primeiraNoCaminho(tabela(origem), tabela(direcao), alcance, centros, raios, ajuda)
	if not n then
		return nil, origem
	end
	return naves[n], origem + direcao * distancia
end

return Combate
