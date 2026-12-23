--!strict
-- Abre o lugar onde o Roblox guarda o progresso. Num jogo que não foi publicado, isso dá erro.

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

-- Os testes no Studio ficam separados do progresso de verdade.
local NOME = if RunService:IsStudio() then "ProgressoTeste" else "Progresso"

return function(): (boolean, any)
	return pcall(DataStoreService.GetDataStore, DataStoreService, NOME)
end
