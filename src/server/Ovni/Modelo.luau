--!strict
-- Monta o OVNI que substitui o personagem padrão (M02). A cor da luz muda com a classe (M03).

local Modelo = {}

local function novaParte(
	nome: string,
	forma: Enum.PartType,
	tamanho: Vector3,
	cor: Color3,
	material: Enum.Material
): Part
	local parte = Instance.new("Part")
	parte.Name = nome
	parte.Shape = forma
	parte.Size = tamanho
	parte.Color = cor
	parte.Material = material
	parte.TopSurface = Enum.SurfaceType.Smooth
	parte.BottomSurface = Enum.SurfaceType.Smooth
	return parte
end

function Modelo.criar(): Model
	local modelo = Instance.new("Model")
	modelo.Name = "StarterCharacter"

	-- Caixa invisível: é ela que bate nos prédios.
	local raiz = novaParte(
		"HumanoidRootPart",
		Enum.PartType.Block,
		Vector3.new(11, 4, 11),
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic
	)
	raiz.Transparency = 1
	raiz.CustomPhysicalProperties = PhysicalProperties.new(0.5, 0, 0, 100, 100)
	raiz.Parent = modelo
	modelo.PrimaryPart = raiz

	local function enfeite(parte: Part, posicao: CFrame)
		parte.CFrame = raiz.CFrame * posicao
		parte.Massless = true
		parte.CanCollide = false
		parte.CanTouch = false
		parte.CanQuery = false
		local solda = Instance.new("WeldConstraint")
		solda.Part0 = raiz
		solda.Part1 = parte
		solda.Parent = parte
		parte.Parent = modelo
	end

	-- O cilindro do Roblox nasce deitado; o giro de 90 graus deixa ele como um disco.
	local deitado = CFrame.Angles(0, 0, math.rad(90))
	enfeite(
		novaParte(
			"Disco",
			Enum.PartType.Cylinder,
			Vector3.new(1.4, 14, 14),
			Color3.fromRGB(165, 170, 180),
			Enum.Material.Metal
		),
		deitado
	)
	enfeite(
		novaParte(
			"Luz",
			Enum.PartType.Cylinder,
			Vector3.new(0.4, 14.4, 14.4),
			Color3.fromRGB(90, 255, 140),
			Enum.Material.Neon
		),
		CFrame.new(0, -0.2, 0) * deitado
	)
	local cupula = novaParte(
		"Cupula",
		Enum.PartType.Ball,
		Vector3.new(6, 6, 6),
		Color3.fromRGB(120, 220, 255),
		Enum.Material.Glass
	)
	cupula.Transparency = 0.4
	enfeite(cupula, CFrame.new(0, 0.6, 0))

	local centro = Instance.new("Attachment")
	centro.Name = "Centro"
	centro.Parent = raiz

	-- Segura o peso, para ele flutuar quando nenhuma tecla está apertada.
	local flutuar = Instance.new("VectorForce")
	flutuar.Name = "Flutuar"
	flutuar.Attachment0 = centro
	flutuar.ApplyAtCenterOfMass = true
	flutuar.RelativeTo = Enum.ActuatorRelativeTo.World
	flutuar.Force = Vector3.new(0, raiz:GetMass() * workspace.Gravity, 0)
	flutuar.Parent = raiz

	-- Não deixa virar quando bate.
	local reto = Instance.new("AlignOrientation")
	reto.Name = "Reto"
	reto.Mode = Enum.OrientationAlignmentMode.OneAttachment
	reto.Attachment0 = centro
	reto.RigidityEnabled = true
	reto.Parent = raiz

	-- O Humanoid só existe para o Roblox tratar o OVNI como personagem (vida e câmera). Ele não anda.
	local humanoide = Instance.new("Humanoid")
	humanoide.RequiresNeck = false
	humanoide.EvaluateStateMachine = false
	humanoide.AutoRotate = false
	humanoide.BreakJointsOnDeath = false
	humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoide.Parent = modelo

	return modelo
end

function Modelo.pintar(modelo: Model, cor: Color3)
	local luz = modelo:WaitForChild("Luz") :: BasePart
	-- O neon clareia muito a cor (o verde virava azul), então começamos de um tom mais escuro.
	luz.Color = Color3.new():Lerp(cor, 0.5)
end

return Modelo
