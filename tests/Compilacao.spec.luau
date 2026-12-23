-- Compila todos os arquivos .luau de src/ (rodar a partir da raiz do repositório).
-- Pega erros de sintaxe, mas não executa o código nem checa tipos.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function listar(pasta: string, saida: { string })
	for _, nome in fs.readDir(pasta) do
		local caminho = `{pasta}/{nome}`
		if fs.isDir(caminho) then
			listar(caminho, saida)
		elseif string.sub(nome, -5) == ".luau" then
			table.insert(saida, caminho)
		end
	end
	return saida
end

return function(esperar)
	local casos = {}
	for _, caminho in listar("src", {}) do
		casos[`compila {caminho}`] = function()
			local ok, erro = pcall(luau.compile, fs.readFile(caminho))
			esperar(ok, tostring(erro))
		end
	end
	return casos
end
