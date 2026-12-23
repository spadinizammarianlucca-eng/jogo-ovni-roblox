--!strict
-- Para onde o jogador está mirando: o que estiver debaixo do círculo no meio da tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigInvasao = require(ReplicatedStorage.Shared.Config.Invasao)

local Mira = {}

-- Devolve a direção que sai do OVNI e vai até o ponto mirado (tamanho 1).
function Mira.direcao(jogador: Player, raiz: BasePart, soCidade: RaycastParams): Vector3
	local olhar = jogador:GetCameraState().CFrame.LookVector
	-- A câmera vem do cliente, então pode vir um valor estragado.
	if olhar.Magnitude ~= olhar.Magnitude or olhar.Magnitude < 0.5 then
		olhar = raiz.CFrame.LookVector
	end
	olhar = olhar.Unit
	-- Da câmera só usamos a direção: a posição é calculada a partir do OVNI, para ninguém atirar de outro lugar.
	local origem = raiz.Position + Vector3.yAxis * ConfigInvasao.alturaMira
	local caminho = olhar * ConfigInvasao.alcanceTiro
	local batida = workspace:Raycast(origem, caminho, soCidade)
	local ate = (if batida then batida.Position else origem + caminho) - raiz.Position
	return if ate.Magnitude > 1 then ate.Unit else olhar
end

return Mira
