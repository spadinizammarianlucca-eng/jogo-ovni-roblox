-- Ponto de entrada do servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigCidade = require(ReplicatedStorage.Shared.Config.Cidade)
local Layout = require(ReplicatedStorage.Shared.Cidade.Layout)
local Alvos = require(script.Parent.Invasao.Alvos)
local Construtor = require(script.Parent.Cidade.Construtor)
local Entrada = require(script.Parent.Ovni.Entrada)
local Poderes = require(script.Parent.Ovni.Poderes)
local Progresso = require(script.Parent.Progresso)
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

local pontos = {}
for _, ponto in layout.spawns do
	table.insert(pontos, Vector3.new(ponto.x, ponto.y, ponto.z))
end
Alvos.iniciar()
Progresso.iniciar()
Poderes.iniciar(cidade, Alvos.acertar)
Tiros.iniciar(cidade, Alvos.acertar)
Rodada.iniciar(cidade, Entrada.iniciar(pontos))
