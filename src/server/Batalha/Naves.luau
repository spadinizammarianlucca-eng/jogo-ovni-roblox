--!strict
-- Todas as naves que estão voando agora: as dos jogadores e as do computador (M21).
-- O resto do servidor usa esta lista e não precisa saber quem é quem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Config.Classes)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local RegrasClasses = require(ReplicatedStorage.Shared.Classes.Regras)

export type Nave = {
	personagem: Model,
	raiz: BasePart,
	humanoide: Humanoid,
	classe: any,
	equipe: any,
	-- nil nas naves do computador.
	jogador: Player?,
	-- Parte do dano normal que ela tira; só as navezinhas do cargueiro têm (M23).
	forca: number?,
	-- Só a nave-mãe gigante tem (M24): o tamanho do alvo e quantos pontos vale.
	raio: number?,
	pontos: number?,
}

-- Quem fez um tiro. Fica guardado no projétil: a nave pode explodir ou mudar de equipe antes de ele chegar.
export type Autor = { equipe: any, jogador: Player?, forca: number? }

local Naves = {}

-- A nave-mãe que pode ser destruída agora (ver Batalha/NavesMae). Só os tiros e os poderes a enxergam.
Naves.gigante = nil :: Nave?

-- Naves do computador. O cliente também procura esta pasta (ver Shared/Efeitos/Naves).
local pasta = Instance.new("Folder")
pasta.Name = "Naves"
pasta.Parent = workspace
Naves.pasta = pasta

local function ler(personagem: Model?, jogador: Player?): Nave?
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	-- Quem explodiu fica sem classe.
	local classe = raiz and RegrasClasses.porId(Classes, raiz:GetAttribute("Classe"))
	if not personagem or not raiz or not humanoide or not classe or humanoide.Health <= 0 then
		return nil
	end
	return {
		personagem = personagem,
		raiz = raiz,
		humanoide = humanoide,
		classe = classe,
		equipe = RegrasClasses.equipeDe(Equipes, classe),
		jogador = jogador,
		forca = raiz:GetAttribute("Forca") :: number?,
	}
end

function Naves.vivas(): { Nave }
	local lista = {}
	for _, jogador in Players:GetPlayers() do
		table.insert(lista, ler(jogador.Character, jogador) :: any)
	end
	for _, personagem in pasta:GetChildren() do
		table.insert(lista, ler(personagem :: Model, nil) :: any)
	end
	return lista
end

function Naves.inimigas(equipe: any): { Nave }
	local lista = {}
	for _, nave in Naves.vivas() do
		if nave.equipe ~= equipe then
			table.insert(lista, nave)
		end
	end
	return lista
end

-- Tudo o que um tiro desta equipe pode acertar.
function Naves.alvos(equipe: any): { Nave }
	local lista = Naves.inimigas(equipe)
	local gigante = Naves.gigante
	if gigante and gigante.equipe ~= equipe and gigante.humanoide.Health > 0 then
		table.insert(lista, gigante)
	end
	return lista
end

-- Torres, laser e naves do computador não veem quem está invisível ou protegido.
function Naves.visivel(nave: Nave): boolean
	return ((nave.raiz:GetAttribute("PoderAte") or 0) :: number) <= time()
		and not nave.personagem:FindFirstChildOfClass("ForceField")
end

return Naves
