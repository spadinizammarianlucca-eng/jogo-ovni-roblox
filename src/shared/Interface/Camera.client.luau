--!strict
-- Levanta a câmera para o OVNI não tampar a mira (M04). O servidor usa a mesma altura em Ovni/Mira.
-- Fica no cliente porque o Roblox zera o CameraOffset quando o personagem nasce.

local Players = game:GetService("Players")

local ConfigInvasao = require(script.Parent.Parent.Config.Invasao)

-- A câmera do Roblox já olha 1,5 stud acima do personagem.
local ALTURA_PADRAO = 1.5

local function levantar(personagem: Model)
	local humanoide = personagem:WaitForChild("Humanoid") :: Humanoid
	humanoide.CameraOffset = Vector3.new(0, ConfigInvasao.alturaMira - ALTURA_PADRAO, 0)
end

local jogador = Players.LocalPlayer
jogador.CharacterAdded:Connect(levantar)
if jogador.Character then
	levantar(jogador.Character)
end
