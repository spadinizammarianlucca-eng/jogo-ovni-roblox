--!strict
-- Todas as naves que este jogador consegue ver: as dos jogadores e as do computador (M21).

local Players = game:GetService("Players")

export type Nave = { personagem: Model, raiz: BasePart, humanoide: Humanoid, jogador: Player? }

local Naves = {}

local function juntar(lista: { Nave }, personagem: Model?, jogador: Player?)
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if personagem and raiz and humanoide then
		table.insert(lista, { personagem = personagem, raiz = raiz, humanoide = humanoide, jogador = jogador })
	end
end

function Naves.todas(): { Nave }
	local lista: { Nave } = {}
	for _, jogador in Players:GetPlayers() do
		juntar(lista, jogador.Character, jogador)
	end
	local pasta = workspace:FindFirstChild("Naves")
	if pasta then
		for _, personagem in pasta:GetChildren() do
			juntar(lista, personagem :: Model, nil)
		end
	end
	return lista
end

return Naves
