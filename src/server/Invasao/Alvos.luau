--!strict
-- Vida dos prédios e das torres (M04, M05). Quem soma os pontos é o módulo Combate (M21). Só o servidor mexe aqui.
-- O cliente recebe avisos pelo RemoteEvent EfeitoInvasao e só desenha (ver Shared/Efeitos).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Combate = require(script.Parent.Parent.Batalha.Combate)
local Naves = require(script.Parent.Parent.Batalha.Naves)
local Regras = require(ReplicatedStorage.Shared.Invasao.Regras)

local TAG_ALVO = "AlvoCidade"

local Alvos = {}

local efeito: RemoteEvent
local predios: { BasePart } = {}
local restantes = 0

-- Como cada parte é quando está de pé.
local normais: { [BasePart]: any } = {}

local function mudarParte(parte: BasePart, dePe: boolean)
	local normal = normais[parte]
	if not normal then
		normal = {
			Transparency = parte.Transparency,
			CanCollide = parte.CanCollide,
			CanQuery = parte.CanQuery,
			CanTouch = parte.CanTouch,
		}
		normais[parte] = normal
	end
	parte.Transparency = if dePe then normal.Transparency else 1
	parte.CanCollide = dePe and normal.CanCollide
	parte.CanQuery = dePe and normal.CanQuery
	parte.CanTouch = dePe and normal.CanTouch
end

-- Um alvo caído continua existindo, escondido, para voltar na próxima rodada.
local function mudarEstado(alvo: BasePart, dePe: boolean)
	mudarParte(alvo, dePe)
	for _, parte in alvo:GetDescendants() do
		if parte:IsA("BasePart") then
			mudarParte(parte, dePe)
		end
	end
	if dePe then
		CollectionService:AddTag(alvo, TAG_ALVO)
	else
		CollectionService:RemoveTag(alvo, TAG_ALVO)
	end
end

function Alvos.esconder(alvo: BasePart)
	mudarEstado(alvo, false)
end

function Alvos.levantar(alvo: BasePart)
	alvo:SetAttribute("Vida", alvo:GetAttribute("VidaMax"))
	mudarEstado(alvo, true)
end

function Alvos.dePe(alvo: BasePart): boolean
	return CollectionService:HasTag(alvo, TAG_ALVO)
end

function Alvos.iniciar()
	efeito = Instance.new("RemoteEvent")
	efeito.Name = "EfeitoInvasao"
	efeito.Parent = ReplicatedStorage

	for _, parte in CollectionService:GetTagged(TAG_ALVO) do
		if parte:IsA("BasePart") then
			table.insert(predios, parte)
		end
	end
	restantes = #predios
end

-- Tira vida dos alvos. Os pontos vão para quem derruba. Fora da rodada, ou com a União da Terra, não faz nada.
function Alvos.acertar(autor: Naves.Autor, alvos: { BasePart }, dano: number, ponto: Vector3)
	if not Combate.aberto() or not autor.equipe.atacaCidade then
		return
	end
	local acertados = {}
	for _, predio in alvos do
		if not CollectionService:HasTag(predio, TAG_ALVO) then
			continue
		end
		local vida, caiu = Regras.danificar(predio:GetAttribute("Vida") :: number, dano)
		predio:SetAttribute("Vida", vida)
		local pontos = predio:GetAttribute("Pontos") :: number
		if caiu then
			-- A rodada acaba quando caem todos os prédios; as torres não contam.
			if predio:GetAttribute("Tipo") ~= "Torre" then
				restantes -= 1
			end
			mudarEstado(predio, false)
			Combate.premiar(autor, pontos, true)
		end
		table.insert(acertados, {
			alvo = predio,
			vida = vida,
			vidaMax = predio:GetAttribute("VidaMax"),
			caiu = caiu,
			pontos = pontos,
		})
	end
	if #acertados > 0 then
		efeito:FireAllClients(autor.jogador, ponto, acertados)
	end
end

-- Derruba na hora, sem dar pontos: foi o destroço da nave-mãe que caiu em cima (M24).
function Alvos.derrubar(alvos: { BasePart }, ponto: Vector3)
	local caidos = {}
	for _, predio in alvos do
		if not Alvos.dePe(predio) then
			continue
		end
		if predio:GetAttribute("Tipo") ~= "Torre" then
			restantes -= 1
		end
		predio:SetAttribute("Vida", 0)
		mudarEstado(predio, false)
		table.insert(caidos, { alvo = predio, vida = 0, vidaMax = 1, caiu = true, pontos = 0 })
	end
	if #caidos > 0 then
		efeito:FireAllClients(nil, ponto, caidos)
	end
end

function Alvos.restantes(): number
	return restantes
end

function Alvos.total(): number
	return #predios
end

-- Levanta a cidade de novo.
function Alvos.recomecar()
	for _, predio in predios do
		Alvos.levantar(predio)
	end
	restantes = #predios
end

return Alvos
