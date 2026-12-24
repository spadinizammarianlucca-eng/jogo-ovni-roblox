--!strict
-- Faz o tiro normal acertar (M04, M21). O tiro é instantâneo: vai reto da nave para onde ela mira.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Combate = require(script.Parent.Parent.Batalha.Combate)
local ConfigInvasao = require(ReplicatedStorage.Shared.Config.Invasao)
local Mira = require(script.Parent.Mira)
local Naves = require(script.Parent.Parent.Batalha.Naves)

export type Acertar = (autor: Naves.Autor, alvos: { BasePart }, dano: number, ponto: Vector3) -> ()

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
		for _, nave in Naves.vivas() do
			local raiz, classe = nave.raiz, nave.classe
			local tiros = (raiz:GetAttribute("Tiros") or 0) :: number
			if tiros <= (tirosFeitos[raiz] or 0) then
				continue
			end
			tirosFeitos[raiz] = tiros

			local inimigas = Naves.inimigas(nave.equipe)
			local caminho = Mira.direcao(nave, inimigas, soCidade) * ConfigInvasao.alcanceTiro
			local batida = workspace:Raycast(raiz.Position, caminho, soCidade)
			local fim = if batida then batida.Position else raiz.Position + caminho
			local alvo, ponto = Combate.noCaminho(inimigas, raiz.Position, fim - raiz.Position)
			if alvo then
				fim = ponto
			end
			local dano = classe.tiro.dano * Combate.forca(nave, alvo ~= nil)
			efeito:FireAllClients(raiz, fim, classe.id, alvo ~= nil or batida ~= nil)
			if alvo then
				Combate.ferir(alvo, dano, nave, fim)
			elseif batida then
				acertar(nave, { batida.Instance :: BasePart }, dano, fim)
			end
		end
	end)
end

return Tiros
