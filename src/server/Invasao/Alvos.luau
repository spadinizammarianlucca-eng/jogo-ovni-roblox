--!strict
-- Vida dos prédios e pontos dos jogadores (M04). Só o servidor mexe aqui.
-- O cliente recebe avisos pelo RemoteEvent EfeitoInvasao e só desenha (ver Shared/Efeitos).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Regras = require(ReplicatedStorage.Shared.Invasao.Regras)

local TAG_ALVO = "AlvoCidade"

local Alvos = {}

local efeito: RemoteEvent
local predios: { BasePart } = {}
local restantes = 0
local aberto = false

local function somar(jogador: Player, atributo: string, valor: number)
	jogador:SetAttribute(atributo, ((jogador:GetAttribute(atributo) or 0) :: number) + valor)
end

local function zerar(jogador: Player)
	jogador:SetAttribute("Pontos", 0)
	jogador:SetAttribute("Predios", 0)
end

-- Um prédio caído continua existindo, escondido, para voltar na próxima rodada.
local function mudarEstado(predio: BasePart, dePe: boolean)
	predio.Transparency = if dePe then 0 else 1
	predio.CanCollide = dePe
	predio.CanQuery = dePe
	predio.CanTouch = dePe
	if dePe then
		CollectionService:AddTag(predio, TAG_ALVO)
	else
		CollectionService:RemoveTag(predio, TAG_ALVO)
	end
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

	Players.PlayerAdded:Connect(zerar)
	for _, jogador in Players:GetPlayers() do
		zerar(jogador)
	end
end

-- Tira vida dos alvos. Os pontos vão para quem derruba. Fora da rodada não faz nada.
function Alvos.acertar(jogador: Player, alvos: { BasePart }, dano: number, ponto: Vector3)
	if not aberto then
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
			restantes -= 1
			mudarEstado(predio, false)
			if jogador.Parent then
				somar(jogador, "Pontos", pontos)
				somar(jogador, "Predios", 1)
			end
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
		efeito:FireAllClients(jogador, ponto, acertados)
	end
end

function Alvos.restantes(): number
	return restantes
end

function Alvos.abrir(valor: boolean)
	aberto = valor
end

-- Levanta a cidade de novo e zera os pontos.
function Alvos.recomecar()
	for _, predio in predios do
		predio:SetAttribute("Vida", predio:GetAttribute("VidaMax"))
		if not CollectionService:HasTag(predio, TAG_ALVO) then
			mudarEstado(predio, true)
		end
	end
	restantes = #predios
	for _, jogador in Players:GetPlayers() do
		zerar(jogador)
	end
end

return Alvos
