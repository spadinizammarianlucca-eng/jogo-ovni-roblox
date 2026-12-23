--!strict
-- Peças que só existem na tela do jogador, usadas por todos os efeitos.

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

return Pecas
