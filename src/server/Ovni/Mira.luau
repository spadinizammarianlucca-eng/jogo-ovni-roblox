--!strict
-- Para onde cada nave está mirando. O jogador mira no que estiver debaixo do círculo no meio da tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Combate = require(script.Parent.Parent.Batalha.Combate)
local ConfigBatalha = require(ReplicatedStorage.Shared.Config.Batalha)
local ConfigInvasao = require(ReplicatedStorage.Shared.Config.Invasao)
local Naves = require(script.Parent.Parent.Batalha.Naves)

local Mira = {}

-- Naves do computador: o piloto escreve aqui para onde está mirando (tamanho 1).
local doRobo: { [BasePart]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any

function Mira.apontar(raiz: BasePart, direcao: Vector3)
	doRobo[raiz] = direcao
end

-- Devolve a direção que sai da nave e vai até o ponto mirado (tamanho 1).
function Mira.direcao(nave: Naves.Nave, inimigas: { Naves.Nave }, soCidade: RaycastParams): Vector3
	local raiz, jogador = nave.raiz, nave.jogador
	if not jogador then
		return doRobo[raiz] or raiz.CFrame.LookVector
	end
	local olhar = jogador:GetCameraState().CFrame.LookVector
	-- A câmera vem do cliente, então pode vir um valor estragado.
	if olhar.Magnitude ~= olhar.Magnitude or olhar.Magnitude < 0.5 then
		olhar = raiz.CFrame.LookVector
	end
	olhar = olhar.Unit
	-- Da câmera só usamos a direção: a posição é calculada a partir da nave, para ninguém atirar de outro lugar.
	local origem = raiz.Position + Vector3.yAxis * ConfigInvasao.alturaMira
	local caminho = olhar * ConfigInvasao.alcanceTiro
	local batida = workspace:Raycast(origem, caminho, soCidade)
	local fim = if batida then batida.Position else origem + caminho
	-- Com uma nave inimiga perto do círculo, o tiro vai para o centro dela.
	local alvo = Combate.noCaminho(inimigas, origem, fim - origem, ConfigBatalha.ajudaMira)
	local ate = (if alvo then alvo.raiz.Position else fim) - raiz.Position
	return if ate.Magnitude > 1 then ate.Unit else olhar
end

return Mira
