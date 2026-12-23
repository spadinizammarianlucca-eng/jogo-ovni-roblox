-- Ponto de entrada do servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigCidade = require(ReplicatedStorage.Shared.Config.Cidade)
local Layout = require(ReplicatedStorage.Shared.Cidade.Layout)
local Construtor = require(script.Parent.Cidade.Construtor)

-- O Baseplate do modelo padrão do Studio ficaria por baixo da cidade.
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then
	baseplate:Destroy()
end

local layout = Layout.gerar(ConfigCidade)
Construtor.construir(layout, workspace)

print(
	string.format(
		"[Cidade] construída: %d prédios, %d partes, %dx%d studs",
		#layout.predios,
		Layout.contarPartes(layout),
		layout.tamanhoTotal.x,
		layout.tamanhoTotal.z
	)
)
