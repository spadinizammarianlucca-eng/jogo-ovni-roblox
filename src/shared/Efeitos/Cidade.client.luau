--!strict
-- Desenha os enfeites da cidade (M07). Só existem na tela: não param tiros nem o OVNI.

local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent
local Config = require(Shared.Config.Cidade)
local Decoracao = require(Shared.Cidade.Decoracao)
local Layout = require(Shared.Cidade.Layout)
local Visual = require(Shared.Config.Visual)

local TAG_ALVO = "AlvoCidade"
-- Quantas peças montar antes de deixar o jogo respirar.
local PECAS_POR_VEZ = 400

local pasta = Instance.new("Folder")
pasta.Name = "EnfeitesDaCidade"
pasta.Parent = workspace

local montadas = 0

local function montar(nome: string, pecas: { Decoracao.Peca }): Model
	local modelo = Instance.new("Model")
	modelo.Name = nome
	for _, peca in pecas do
		local parte = Instance.new("Part")
		parte.Anchored = true
		parte.CanCollide = false
		parte.CanTouch = false
		parte.CanQuery = false
		parte.CastShadow = false
		parte.Material = (Enum.Material :: any)[peca.material]
		parte.Color = Color3.fromRGB(peca.cor[1], peca.cor[2], peca.cor[3])
		local t = peca.tamanho
		local lugar = CFrame.new(peca.centro.x, peca.centro.y, peca.centro.z)
		if peca.forma == "Cylinder" then
			-- O cilindro do Roblox nasce deitado no eixo X.
			parte.Shape = Enum.PartType.Cylinder
			parte.Size = Vector3.new(t.y, t.x, t.z)
			lugar *= CFrame.Angles(0, 0, math.rad(90))
		else
			if peca.forma == "Ball" then
				parte.Shape = Enum.PartType.Ball
			end
			parte.Size = Vector3.new(t.x, t.y, t.z)
		end
		parte.CFrame = lugar
		if peca.luz then
			local luz = Instance.new("PointLight")
			luz.Range = peca.luz
			luz.Color = parte.Color
			luz.Brightness = 4
			luz.Shadows = false
			luz.Parent = parte
		end
		parte.Parent = modelo
		montadas += 1
		if montadas % PECAS_POR_VEZ == 0 then
			task.wait()
		end
	end
	return modelo
end

local layout = Layout.gerar(Config)
local enfeites: { [string]: Model } = {}

-- O servidor tira a etiqueta quando o prédio cai e põe de volta quando ele levanta.
-- Um prédio longe, que o Roblox tirou da memória, também perde a etiqueta aqui.
local function atualizar(alvo: Instance, dePe: boolean)
	local enfeite = enfeites[alvo.Name]
	if enfeite then
		enfeite.Parent = if dePe then pasta else nil
	end
end

CollectionService:GetInstanceAddedSignal(TAG_ALVO):Connect(function(alvo)
	atualizar(alvo, true)
end)
CollectionService:GetInstanceRemovedSignal(TAG_ALVO):Connect(function(alvo)
	atualizar(alvo, false)
end)

montar("Ruas", Decoracao.ruas(layout, Config, Visual)).Parent = pasta
for _, predio in layout.predios do
	local nome = Layout.nomeDoPredio(predio.id)
	enfeites[nome] = montar(nome, Decoracao.predio(predio, Config, Visual))
	for _, alvo in CollectionService:GetTagged(TAG_ALVO) do
		if alvo.Name == nome then
			atualizar(alvo, true)
			break
		end
	end
end
