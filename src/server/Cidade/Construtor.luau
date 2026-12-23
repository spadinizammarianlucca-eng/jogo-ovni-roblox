--!strict
-- Constrói a cidade no Workspace a partir do layout gerado (M01).

local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config.Cidade)
local Decoracao = require(Shared.Cidade.Decoracao)
local Layout = require(Shared.Cidade.Layout)
local Visual = require(Shared.Config.Visual)

assert(Decoracao.validar(Visual))

local Construtor = {}

Construtor.TAG_ALVO = "AlvoCidade"
Construtor.TAG_SPAWN = "SpawnOVNI"

local function v3(v: Layout.Vetor): Vector3
	return Vector3.new(v.x, v.y, v.z)
end

local function novaParte(nome: string, bloco: Layout.Bloco, pai: Instance): Part
	local parte = Instance.new("Part")
	parte.Name = nome
	parte.Anchored = true
	parte.Size = v3(bloco.tamanho)
	parte.Position = v3(bloco.centro)
	parte.TopSurface = Enum.SurfaceType.Smooth
	parte.BottomSurface = Enum.SurfaceType.Smooth
	parte.Parent = pai
	return parte
end

local function pasta(nome: string, pai: Instance): Folder
	local f = Instance.new("Folder")
	f.Name = nome
	f.Parent = pai
	return f
end

function Construtor.construir(layout: Layout.LayoutCidade, pai: Instance): Folder
	local cidade = Instance.new("Folder")
	cidade.Name = "Cidade"
	cidade:SetAttribute("LimiteMin", v3(layout.limites.min))
	cidade:SetAttribute("LimiteMax", v3(layout.limites.max))

	local chao = novaParte("Chao", layout.chao, cidade)
	chao.Material = Enum.Material.Asphalt
	chao.Color = Color3.fromRGB(50, 50, 55)

	local calcadas = pasta("Calcadas", cidade)
	for n, bloco in layout.calcadas do
		local parte = novaParte(string.format("Calcada_%02d", n), bloco, calcadas)
		parte.Material = Enum.Material.Concrete
		parte.Color = Color3.fromRGB(170, 170, 165)
	end

	local predios = pasta("Predios", cidade)
	for _, predio in layout.predios do
		local parte = novaParte(Layout.nomeDoPredio(predio.id), predio, predios)
		local estilo = Decoracao.estilo(predio, Config, Visual)
		parte.Material = (Enum.Material :: any)[estilo.material]
		parte.Color = Color3.fromRGB(estilo.cor[1], estilo.cor[2], estilo.cor[3])
		parte:SetAttribute("Tipo", predio.tipo)
		parte:SetAttribute("Vida", predio.vida)
		parte:SetAttribute("VidaMax", predio.vida)
		parte:SetAttribute("Pontos", predio.pontos)
		CollectionService:AddTag(parte, Construtor.TAG_ALVO)
	end

	local spawns = pasta("SpawnsOVNI", cidade)
	for n, posicao in layout.spawns do
		local parte =
			novaParte(string.format("Spawn_%d", n), { centro = posicao, tamanho = { x = 8, y = 1, z = 8 } }, spawns)
		parte.Transparency = 1
		parte.CanCollide = false
		parte.CanQuery = false
		parte.CanTouch = false
		CollectionService:AddTag(parte, Construtor.TAG_SPAWN)
	end

	cidade.Parent = pai
	return cidade
end

return Construtor
