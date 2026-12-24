-- Ponto de entrada do servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigCidade = require(ReplicatedStorage.Shared.Config.Cidade)
local ConfigVoo = require(ReplicatedStorage.Shared.Config.Voo)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local Fisica = require(ReplicatedStorage.Shared.Voo.Fisica)
local Layout = require(ReplicatedStorage.Shared.Cidade.Layout)
local Alvos = require(script.Parent.Invasao.Alvos)
local Construtor = require(script.Parent.Cidade.Construtor)
local Entrada = require(script.Parent.Ovni.Entrada)
local Poderes = require(script.Parent.Ovni.Poderes)
local Progresso = require(script.Parent.Progresso)
local Robos = require(script.Parent.Batalha.Robos)
local Rodada = require(script.Parent.Invasao.Rodada)
local Tiros = require(script.Parent.Ovni.Tiros)

-- O Baseplate do modelo padrão do Studio ficaria por baixo da cidade.
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then
	baseplate:Destroy()
end

local layout = Layout.gerar(ConfigCidade)
local cidade = Construtor.construir(layout, workspace)

print(
	string.format(
		"[Cidade] construída: %d prédios, %d partes, %dx%d studs",
		#layout.predios,
		Layout.contarPartes(layout),
		layout.tamanhoTotal.x,
		layout.tamanhoTotal.z
	)
)

-- Cada equipe nasce de um lado da cidade (M21).
local pontos: { [string]: { Vector3 } } = {}
for n, equipe in Equipes do
	local porEquipe = #layout.spawns // #Equipes
	pontos[equipe.id] = {}
	for i = (n - 1) * porEquipe + 1, n * porEquipe do
		local ponto = layout.spawns[i]
		table.insert(pontos[equipe.id], Vector3.new(ponto.x, ponto.y, ponto.z))
	end
end
Alvos.iniciar()
Progresso.iniciar()
Poderes.iniciar(cidade, Alvos.acertar)
Tiros.iniciar(cidade, Alvos.acertar)
Robos.iniciar(cidade, pontos, Fisica.limitesDoVoo(ConfigVoo, layout.limites))
Rodada.iniciar(cidade, Entrada.iniciar(pontos))
