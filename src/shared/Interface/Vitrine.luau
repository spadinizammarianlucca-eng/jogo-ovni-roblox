--!strict
-- Janelinha que mostra um modelo em 3D (M08). Usada na escolha da equipe e da nave.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Altura de modelo, em studs, que cabe inteira na janelinha sem afastar a câmera.
local ALTURA_VITRINE = 13.4
-- O mesmo para a diagonal: o Dragão (M17) é grande para todos os lados e saía cortado.
local DIAGONAL_VITRINE = 28

local function vitrine(nome: string): (ViewportFrame, (id: string) -> (), (angulo: number) -> ())
	local janela = Instance.new("ViewportFrame")
	janela.Name = nome
	janela.BackgroundTransparency = 1
	janela.Ambient = Color3.fromRGB(235, 230, 245)
	janela.LightColor = Color3.fromRGB(255, 240, 225)
	janela.LightDirection = Vector3.new(0.5, -1, 0.8)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.Parent = janela
	janela.CurrentCamera = camera

	local meio, zoom, ultimoAngulo = 0.6, 1, math.rad(-22)
	local function girar(angulo: number)
		ultimoAngulo = angulo
		local lugar = CFrame.Angles(0, angulo, 0) * Vector3.new(0, 5.9, -27) * zoom
		local alvo = Vector3.new(0, meio, 0)
		camera.CFrame = CFrame.lookAt(alvo + lugar, alvo)
	end
	girar(ultimoAngulo)

	local pedido = 0
	local function mostrar(id: string)
		pedido += 1
		local meu = pedido
		local antigo = janela:FindFirstChildOfClass("Model")
		if antigo then
			antigo:Destroy()
		end
		task.spawn(function()
			-- O servidor põe os modelos aqui conforme carregam.
			local prontos = ReplicatedStorage:WaitForChild("Ovnis")
			local pronto = prontos:WaitForChild(id, 60)
			if pronto and meu == pedido then
				local modelo = pronto:Clone()
				-- Os maiores (M11, M17) não cabiam: a câmera se afasta e mira no meio deles.
				local caixa, tamanho = modelo:GetBoundingBox()
				zoom = math.max(1, tamanho.Y / ALTURA_VITRINE, tamanho.Magnitude / DIAGONAL_VITRINE)
				meio = if zoom > 1 then caixa.Position.Y else 0.6
				girar(ultimoAngulo)
				modelo.Parent = janela
			end
		end)
	end
	return janela, mostrar, girar
end

return vitrine
