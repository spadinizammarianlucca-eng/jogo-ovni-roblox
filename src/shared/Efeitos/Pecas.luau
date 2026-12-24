--!strict
-- Peças que só existem na tela do jogador, usadas por todos os efeitos.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Pecas = {}

local pasta = Instance.new("Folder")
pasta.Name = "EfeitosLocais"
pasta.Parent = workspace
Pecas.pasta = pasta

-- Deixa a parte só para enxergar: não bate, não cai e não atrapalha a mira.
function Pecas.soVisual(parte: BasePart)
	parte.Anchored = true
	parte.CanCollide = false
	parte.CanTouch = false
	parte.CanQuery = false
	parte.CastShadow = false
	parte.Parent = pasta
end

function Pecas.brilho(forma: Enum.PartType, tamanho: Vector3, cor: Color3): Part
	local parte = Instance.new("Part")
	parte.Shape = forma
	parte.Size = tamanho
	parte.Color = cor
	parte.Material = Enum.Material.Neon
	Pecas.soVisual(parte)
	return parte
end

-- Uma bola de luz que cresce e some.
function Pecas.explosao(ponto: Vector3, diametro: number, segundos: number, cor: Color3)
	local bola = Pecas.brilho(Enum.PartType.Ball, Vector3.one, cor)
	bola.Position = ponto
	TweenService:Create(bola, TweenInfo.new(segundos), { Size = Vector3.one * diametro, Transparency = 1 }):Play()
	Debris:AddItem(bola, segundos)
end

-- Um prédio que cai afunda no chão e entorta. A parede e os enfeites usam as mesmas contas.
function Pecas.segundosDaQueda(altura: number): number
	return 0.8 + altura / 100
end

function Pecas.fimDaQueda(inicio: CFrame, altura: number): CFrame
	return (inicio - Vector3.yAxis * (altura + 6)) * CFrame.Angles(math.rad(6), 0, math.rad(8))
end

return Pecas
