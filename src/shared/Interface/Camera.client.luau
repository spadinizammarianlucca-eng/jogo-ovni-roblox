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

	-- A nave nasce virada para a cidade; a câmera olha para lá também, um pouco para baixo (M21).
	-- O servidor põe a nave no lugar junto com a classe, então espera a classe chegar.
	local raiz = personagem:WaitForChild("HumanoidRootPart") :: BasePart
	local desde = os.clock()
	while not raiz:GetAttribute("Classe") and os.clock() - desde < 3 do
		task.wait()
	end
	task.wait()
	local camera = workspace.CurrentCamera
	if camera and raiz.Parent then
		local pos = raiz.Position
		camera.CFrame = CFrame.lookAt(pos, Vector3.new(0, pos.Y - 60, 0))
	end
end

local jogador = Players.LocalPlayer
jogador.CharacterAdded:Connect(levantar)
if jogador.Character then
	levantar(jogador.Character)
end
