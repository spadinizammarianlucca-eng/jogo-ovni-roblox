--!strict
-- Faz o tiro normal acertar (M04). O tiro é instantâneo: vai reto do OVNI para onde a câmera olha.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Classes = require(ReplicatedStorage.Shared.Config.Classes)
local ConfigInvasao = require(ReplicatedStorage.Shared.Config.Invasao)
local Mira = require(script.Parent.Mira)
local Regras = require(ReplicatedStorage.Shared.Classes.Regras)

export type Acertar = (jogador: Player, alvos: { BasePart }, dano: number, ponto: Vector3) -> ()

local Tiros = {}

function Tiros.iniciar(cidade: Instance, acertar: Acertar)
	-- Só desenho: se um aviso se perder na internet, não tem problema.
	local efeito = Instance.new("UnreliableRemoteEvent")
	efeito.Name = "EfeitoTiro"
	efeito.Parent = ReplicatedStorage

	local soCidade = RaycastParams.new()
	soCidade.FilterType = Enum.RaycastFilterType.Include
	soCidade.FilterDescendantsInstances = { cidade }

	local tirosFeitos: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any

	RunService.PostSimulation:Connect(function()
		for _, jogador in Players:GetPlayers() do
			local personagem = jogador.Character
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not raiz then
				continue
			end
			local tiros = (raiz:GetAttribute("Tiros") or 0) :: number
			local classe = Regras.porId(Classes, raiz:GetAttribute("Classe"))
			if not classe or tiros <= (tirosFeitos[raiz] or 0) then
				continue
			end
			tirosFeitos[raiz] = tiros

			local caminho = Mira.direcao(jogador, raiz, soCidade) * ConfigInvasao.alcanceTiro
			local batida = workspace:Raycast(raiz.Position, caminho, soCidade)
			local fim = if batida then batida.Position else raiz.Position + caminho
			efeito:FireAllClients(raiz, fim, classe.id, batida ~= nil)
			if batida then
				acertar(jogador, { batida.Instance :: BasePart }, classe.tiro.dano, fim)
			end
		end
	end)
end

return Tiros
