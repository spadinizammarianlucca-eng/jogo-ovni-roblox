--!strict
-- Carrega e salva o progresso de UM jogador, tentando de novo quando falha (M06).
-- Não usa APIs do Roblox direto: a loja e a espera vêm de fora, para testar as falhas com Lune.

local Regras = require("./Regras")

-- loja: um DataStore, ou uma imitação dele nos testes.
export type Ambiente = {
	loja: any,
	esperar: (number) -> (),
	sortear: () -> number,
	novoId: () -> string,
}

local TENTATIVAS = 4
local ESPERA_BASE = 1

local Cofre = {}
Cofre.__index = Cofre

function Cofre.novo(ambiente: Ambiente, userId: number)
	return setmetatable({
		ambiente = ambiente,
		userId = userId,
		-- O número do jogador fica na chave para o Roblox poder apagar os dados dele, se ele pedir.
		chave = `User_{userId}`,
		dados = nil :: Regras.Dados?,
		pendente = Regras.semGanho(),
		-- Pacote que está sendo gravado. Só muda depois de dar certo, para a repetição ser igual.
		lote = nil :: { id: string, ganho: Regras.Ganho }?,
		salvando = false,
		ultimoErro = nil :: string?,
	}, Cofre)
end

export type Cofre = typeof(Cofre.novo(nil :: any, 0))

-- Tenta algumas vezes, esperando cada vez mais. O sorteio evita que todos os servidores tentem juntos.
local function insistir(self: Cofre, tentar: () -> ()): boolean
	for tentativa = 1, TENTATIVAS do
		local ok, erro = pcall(tentar)
		if ok then
			self.ultimoErro = nil
			return true
		end
		self.ultimoErro = tostring(erro)
		if tentativa < TENTATIVAS then
			local espera = ESPERA_BASE * 2 ^ (tentativa - 1)
			self.ambiente.esperar(espera * (1 + self.ambiente.sortear() / 2))
		end
	end
	return false
end

function Cofre.carregar(self: Cofre): boolean
	local valor
	local ok = insistir(self, function()
		valor = self.ambiente.loja:GetAsync(self.chave)
	end)
	-- Se um salvamento terminou antes, ele já trouxe dados mais novos.
	if self.dados then
		return true
	end
	if not ok then
		return false
	end
	self.dados = Regras.ler(valor)
	if not self.dados then
		self.ultimoErro = "os dados salvos não foram entendidos"
	end
	return self.dados ~= nil
end

function Cofre.somar(self: Cofre, ganho: Regras.Ganho)
	self.pendente = Regras.juntarGanhos(self.pendente, ganho)
end

-- O progresso com tudo o que já foi ganho, mesmo o que ainda não foi salvo. nil = não consegui carregar.
function Cofre.ver(self: Cofre): Regras.Dados?
	local dados = self.dados
	if not dados then
		return nil
	end
	if self.lote then
		dados = Regras.comGanho(dados, self.lote.ganho)
	end
	return Regras.comGanho(dados, self.pendente)
end

-- Grava tudo o que falta. Se não conseguir, guarda para a próxima vez e devolve false.
function Cofre.salvar(self: Cofre): boolean
	while self.salvando do
		self.ambiente.esperar(0.1)
	end
	self.salvando = true
	local ok = true
	while ok and (self.lote or Regras.temGanho(self.pendente)) do
		local lote = self.lote
		if not lote then
			lote = { id = self.ambiente.novoId(), ganho = self.pendente }
			self.lote = lote
			self.pendente = Regras.semGanho()
		end
		local gravado: Regras.Dados? = nil
		ok = insistir(self, function()
			gravado = nil
			self.ambiente.loja:UpdateAsync(self.chave, function(atual)
				gravado = Regras.aplicar(atual, (lote :: any).ganho, (lote :: any).id)
				return gravado, { self.userId }
			end)
		end)
		if ok and gravado then
			self.dados = gravado
			self.lote = nil
		elseif ok then
			self.ultimoErro = "os dados salvos não foram entendidos"
			ok = false
		end
	end
	self.salvando = false
	return ok
end

return Cofre
