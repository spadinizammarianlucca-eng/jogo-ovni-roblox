-- Executa os testes fora do Studio, com Lune, a partir da raiz do repositório:
--   lune run tests/rodar.luau
-- Testa a lógica dos módulos puros (sem APIs do Roblox) e se todo src/ compila.

local process = require("@lune/process")

local arquivos = {
	"./Compilacao.spec",
	"./Layout.spec",
	"./Decoracao.spec",
	"./Voo.spec",
	"./Classes.spec",
	"./Invasao.spec",
	"./Defesa.spec",
	"./Batalha.spec",
	"./Tecnologia.spec",
	"./Cargueiro.spec",
	"./NavesMae.spec",
	"./Progresso.spec",
}

local total, falhas = 0, 0

local function esperar(condicao: any, mensagem: string)
	if not condicao then
		error(mensagem, 2)
	end
end

for _, caminho in arquivos do
	local casos = require(caminho)
	for nome, fn in casos(esperar) do
		total += 1
		local ok, erro = pcall(fn)
		if ok then
			print(`  ok    {nome}`)
		else
			falhas += 1
			print(`  FALHA {nome}\n        {erro}`)
		end
	end
end

print(`\n{total - falhas}/{total} testes passaram`)
if falhas > 0 then
	process.exit(1)
end
