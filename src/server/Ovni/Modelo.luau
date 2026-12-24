--!strict
-- Monta o OVNI que substitui o personagem padrão (M02) e veste nele o modelo 3D da classe (M08).
-- O disco simples só aparece se o Roblox não conseguir carregar o modelo.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modelos = require(ReplicatedStorage.Shared.Config.Modelos)

-- "gasto" é o nome da textura de metal gasto, que fica no default.project.json (M13).
-- A textura escurece a cor e o céu a deixa azulada; por isso aqui elas são claras e quentes.
local MATERIAIS: { [string]: { cor: Color3, material: Enum.Material, gasto: string? } } = {
	Escuro = { cor = Color3.fromRGB(160, 168, 180), material = Enum.Material.Metal, gasto = "Casco" },
	Metal = { cor = Color3.fromRGB(176, 184, 196), material = Enum.Material.Metal, gasto = "Aco" },
	Luz = { cor = Color3.new(1, 1, 1), material = Enum.Material.Neon }, -- a cor vem da classe
}

-- Fica no ReplicatedStorage porque a tela de escolha também mostra os modelos.
local prontos = Instance.new("Folder")
prontos.Name = "Ovnis"

local Modelo = {}

-- Grupo de colisão das naves: as do computador não batem nelas (ver Batalha/Robos).
Modelo.GRUPO = "Naves"

local function corDaLuz(classe: any): Color3
	-- O neon clareia muito a cor (o verde virava azul), então começamos de um tom mais escuro.
	return Color3.new():Lerp(Color3.fromRGB(table.unpack(classe.cor)), 0.5)
end

-- Os exclusivos têm a sua cor de blindagem (M17).
local function corDaParte(nome: string, classe: any): Color3
	if nome == "Luz" then
		return corDaLuz(classe)
	elseif nome == "Escuro" and classe.casco then
		return Color3.fromRGB(table.unpack(classe.casco))
	end
	return MATERIAIS[nome].cor
end

local function carregar(classe: any)
	local modelo = Instance.new("Model")
	modelo.Name = classe.id
	for nome, dados in Modelos[classe.id] do
		local malha = AssetService:CreateMeshPartAsync(
			Content.fromAssetId(dados.malha),
			{ CollisionFidelity = Enum.CollisionFidelity.Box }
		)
		malha.Name = nome
		malha.Size = Vector3.new(table.unpack(dados.tamanho))
		-- O importador do Studio vira cada malha de costas; o giro desfaz isso.
		malha.CFrame = CFrame.new(table.unpack(dados.centro)) * CFrame.Angles(0, math.pi, 0)
		malha.Color = corDaParte(nome, classe)
		malha.Material = MATERIAIS[nome].material
		malha.MaterialVariant = MATERIAIS[nome].gasto or ""
		malha.Massless = true
		malha.CanCollide = false
		malha.CanTouch = false
		malha.CanQuery = false
		malha.Parent = modelo
	end
	modelo.Parent = prontos
end

-- Carrega todos ao mesmo tempo, sem segurar o começo do jogo.
function Modelo.carregarTodos(classes: any)
	prontos.Parent = ReplicatedStorage
	for _, classe in classes do
		task.spawn(function()
			for tentativa = 1, 3 do
				local ok, erro = pcall(carregar, classe)
				if ok then
					return
				end
				warn(`[OVNI] não consegui carregar o modelo {classe.id} (tentativa {tentativa}): {erro}`)
				task.wait(2 * tentativa)
			end
		end)
	end
end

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
	raiz.CollisionGroup = Modelo.GRUPO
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

-- Tira da tela tudo menos a caixa invisível.
function Modelo.despir(personagem: Model)
	for _, parte in personagem:GetChildren() do
		if parte:IsA("BasePart") and parte.Name ~= "HumanoidRootPart" then
			parte:Destroy()
		end
	end
end

-- Troca o disco simples pelo modelo da classe.
function Modelo.vestir(personagem: Model, classe: any)
	local raiz = personagem:WaitForChild("HumanoidRootPart") :: BasePart
	local pronto = prontos:FindFirstChild(classe.id)
	if not pronto then
		local luz = personagem:FindFirstChild("Luz") :: BasePart?
		if luz then
			luz.Color = corDaLuz(classe)
		end
		return
	end
	Modelo.despir(personagem)
	for _, original in pronto:GetChildren() do
		local parte = original:Clone() :: BasePart
		parte.CFrame = raiz.CFrame * parte.CFrame
		local solda = Instance.new("WeldConstraint")
		solda.Part0 = raiz
		solda.Part1 = parte
		solda.Parent = parte
		parte.Parent = personagem
	end
end

return Modelo
