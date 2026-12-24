--!strict
-- Nível de tecnologia da União da Terra nesta rodada (M22). Só o servidor mexe aqui.
-- O cliente lê os atributos Pedacos e Tecnologia (o nível) da pasta Rodada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Tecnologia)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local Naves = require(script.Parent.Naves)
local Regras = require(ReplicatedStorage.Shared.Batalha.Tecnologia)
local RegrasClasses = require(ReplicatedStorage.Shared.Classes.Regras)

assert(Regras.validar(Config))

local Tecnologia = {}

local pedacos, nivel = 0, 0
local estado: Instance? = nil

local function mostrar()
	if estado then
		estado:SetAttribute("Pedacos", pedacos)
		estado:SetAttribute("Tecnologia", nivel)
	end
end

function Tecnologia.iniciar(pasta: Instance)
	estado = pasta
	mostrar()
end

function Tecnologia.recomecar()
	pedacos, nivel = 0, 0
	mostrar()
end

function Tecnologia.dano(equipe: any): number
	return if equipe.capturaPedacos then Regras.dano(Config, nivel) else 1
end

-- A vida máxima com que uma nave desta classe nasce agora.
function Tecnologia.vidaMax(classe: any): number
	local equipe = RegrasClasses.equipeDe(Equipes, classe)
	return if equipe.capturaPedacos then Regras.vidaMax(Config, nivel, classe.vida) else classe.vida
end

function Tecnologia.somar()
	pedacos += 1
	local novo = Regras.nivel(Config, pedacos)
	if novo > nivel then
		nivel = novo
		-- Quem já está voando ganha a vida nova na hora.
		for _, nave in Naves.vivas() do
			local vidaMax = Tecnologia.vidaMax(nave.classe)
			local ganho = vidaMax - nave.humanoide.MaxHealth
			if ganho > 0 then
				nave.humanoide.MaxHealth = vidaMax
				nave.humanoide.Health += ganho
			end
		end
	end
	mostrar()
end

return Tecnologia
