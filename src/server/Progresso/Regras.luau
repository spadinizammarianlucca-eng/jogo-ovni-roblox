--!strict
-- Contas do progresso salvo (M06). Módulo PURO: sem APIs do Roblox, testado com Lune.
-- O que se grava é sempre "some isto ao que já está lá", nunca "o total é este".
-- Assim um servidor com dados velhos não consegue apagar dados novos.

export type Dados = {
	versao: number,
	recorde: number,
	pontos: number,
	destruidos: number,
	rodadas: number,
	ovni: string?,
	-- Últimos pacotes já somados: um pacote repetido por causa de falha não conta duas vezes.
	lotes: { string },
}

export type Ganho = { recorde: number, pontos: number, destruidos: number, rodadas: number, ovni: string? }

local Regras = {}

Regras.VERSAO = 1
local MAX_LOTES = 5
local CAMPOS = { "recorde", "pontos", "destruidos", "rodadas" }

function Regras.novo(): Dados
	return { versao = Regras.VERSAO, recorde = 0, pontos = 0, destruidos = 0, rodadas = 0, ovni = nil, lotes = {} }
end

function Regras.semGanho(): Ganho
	return { recorde = 0, pontos = 0, destruidos = 0, rodadas = 0, ovni = nil }
end

-- Confere o que veio do cofre. Devolve nil se não der para entender: nesse caso ninguém grava por cima.
function Regras.ler(valor: any): Dados?
	if valor == nil then
		return Regras.novo()
	end
	if type(valor) ~= "table" or valor.versao ~= Regras.VERSAO then
		return nil
	end
	local dados = Regras.novo() :: any
	for _, campo in CAMPOS do
		local n = valor[campo]
		if n == nil then
			continue
		end
		if type(n) ~= "number" or not (n >= 0 and n < math.huge) then
			return nil
		end
		dados[campo] = n
	end
	if type(valor.ovni) == "string" then
		dados.ovni = valor.ovni
	end
	if type(valor.lotes) == "table" then
		dados.lotes = table.clone(valor.lotes)
	end
	return dados
end

local function juntar(a: any, b: any): any
	local novo = table.clone(a)
	novo.recorde = math.max(a.recorde, b.recorde)
	novo.pontos = a.pontos + b.pontos
	novo.destruidos = a.destruidos + b.destruidos
	novo.rodadas = a.rodadas + b.rodadas
	novo.ovni = b.ovni or a.ovni
	return novo
end

function Regras.juntarGanhos(a: Ganho, b: Ganho): Ganho
	return juntar(a, b)
end

function Regras.temGanho(ganho: Ganho): boolean
	return ganho.recorde > 0 or ganho.pontos > 0 or ganho.destruidos > 0 or ganho.rodadas > 0 or ganho.ovni ~= nil
end

-- Só para mostrar na tela: os dados como vão ficar depois de salvar.
function Regras.comGanho(dados: Dados, ganho: Ganho): Dados
	return juntar(dados, ganho)
end

-- O que deve ficar gravado depois de somar o pacote. nil = não grave nada.
function Regras.aplicar(valor: any, ganho: Ganho, lote: string): Dados?
	local dados = Regras.ler(valor)
	if not dados or table.find(dados.lotes, lote) then
		return dados
	end
	local novo = juntar(dados, ganho) :: Dados
	novo.lotes = table.clone(dados.lotes)
	table.insert(novo.lotes, lote)
	while #novo.lotes > MAX_LOTES do
		table.remove(novo.lotes, 1)
	end
	return novo
end

-- O ganho de uma rodada. Quem sai no meio leva os pontos, mas a rodada não conta como jogada.
function Regras.daRodada(pontos: number, destruidos: number, terminou: boolean): Ganho
	return {
		recorde = pontos,
		pontos = pontos,
		destruidos = destruidos,
		rodadas = if terminou then 1 else 0,
		ovni = nil,
	}
end

return Regras
