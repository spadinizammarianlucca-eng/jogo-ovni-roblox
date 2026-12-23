local Cofre = require("../src/server/Progresso/Cofre")
local Regras = require("../src/server/Progresso/Regras")

-- Imita o DataStore: guarda uma cópia e pode falhar antes de gravar ou depois (resposta perdida).
local function lojaFalsa(inicial: any)
	local loja = { valor = inicial, falharAntes = 0, falharDepois = 0, leituras = 0, gravacoes = 0 }
	local function talvezFalhar(self, campo)
		if self[campo] > 0 then
			self[campo] -= 1
			error("falha de mentira")
		end
	end
	function loja.GetAsync(self, _chave)
		self.leituras += 1
		talvezFalhar(self, "falharAntes")
		return self.valor
	end
	function loja.UpdateAsync(self, _chave, mudar)
		talvezFalhar(self, "falharAntes")
		-- O Roblox pode chamar a função mais de uma vez; só a última resposta vale.
		mudar(self.valor)
		local novo = mudar(self.valor)
		if novo ~= nil then
			self.valor = novo
			self.gravacoes += 1
		end
		talvezFalhar(self, "falharDepois")
		return self.valor
	end
	return loja
end

local function abrir(loja)
	local esperas, ids = {}, 0
	local cofre = Cofre.novo({
		loja = loja,
		esperar = function(s)
			table.insert(esperas, s)
		end,
		sortear = function()
			return 0.5
		end,
		novoId = function()
			ids += 1
			return `lote{ids}-{tostring(esperas)}`
		end,
	}, 123)
	return cofre, esperas
end

return function(esperar)
	local casos = {}

	casos["progresso: jogador novo começa do zero"] = function()
		local cofre = abrir(lojaFalsa(nil))
		esperar(cofre.chave == "User_123", cofre.chave)
		esperar(cofre:carregar(), "deveria carregar")
		local d = cofre:ver()
		esperar(d.recorde == 0 and d.pontos == 0 and d.rodadas == 0 and d.ovni == nil, "deveria ser zero")
		esperar(cofre:salvar() and cofre.ambiente.loja.gravacoes == 0, "sem ganho não grava")
	end

	casos["progresso: soma as rodadas e guarda o maior recorde"] = function()
		local loja = lojaFalsa(nil)
		local cofre = abrir(loja)
		cofre:carregar()
		cofre:somar(Regras.daRodada(200, 7, true))
		cofre:salvar()
		cofre:somar(Regras.daRodada(50, 2, true))
		cofre:salvar()
		local outro = abrir(loja)
		outro:carregar()
		local d = outro:ver()
		esperar(d.recorde == 200 and d.pontos == 250 and d.destruidos == 9 and d.rodadas == 2, "contas erradas")
	end

	casos["progresso: sair no meio guarda os pontos, mas não conta a rodada"] = function()
		local g = Regras.daRodada(80, 3, false)
		esperar(g.pontos == 80 and g.recorde == 80 and g.rodadas == 0, "ganho errado")
	end

	casos["progresso: o último OVNI fica guardado"] = function()
		local loja = lojaFalsa(nil)
		local cofre = abrir(loja)
		local g = Regras.semGanho()
		g.ovni = "Recruta"
		cofre:somar(g)
		cofre:somar(Regras.daRodada(10, 1, true))
		esperar(cofre:salvar() and loja.valor.ovni == "Recruta" and loja.valor.pontos == 10, "ovni perdido")
	end

	casos["progresso: tenta de novo e espera cada vez mais"] = function()
		local loja = lojaFalsa({ versao = 1, recorde = 90, pontos = 500 })
		loja.falharAntes = 3
		local cofre, esperas = abrir(loja)
		esperar(cofre:carregar(), "deveria conseguir na quarta vez")
		esperar(loja.leituras == 4 and #esperas == 3, "número de tentativas")
		esperar(esperas[1] < esperas[2] and esperas[2] < esperas[3], "espera deveria crescer")
		esperar(cofre:ver().recorde == 90, "recorde")
	end

	casos["progresso: se não conseguiu ler, não apaga o que estava salvo"] = function()
		local loja = lojaFalsa({ versao = 1, recorde = 900, pontos = 5000, destruidos = 80, rodadas = 12 })
		loja.falharAntes = 4
		local cofre = abrir(loja)
		esperar(not cofre:carregar() and cofre:ver() == nil, "deveria falhar")
		cofre:somar(Regras.daRodada(30, 1, true))
		esperar(cofre:salvar(), "a loja voltou, deveria salvar")
		local v = loja.valor
		esperar(v.recorde == 900 and v.pontos == 5030 and v.rodadas == 13, "apagou o progresso antigo")
		esperar(cofre:ver().recorde == 900, "deveria passar a conhecer o recorde")
	end

	casos["progresso: se não conseguiu salvar, guarda para a próxima vez"] = function()
		local loja = lojaFalsa(nil)
		local cofre = abrir(loja)
		cofre:carregar()
		loja.falharAntes = 4
		cofre:somar(Regras.daRodada(100, 4, true))
		esperar(not cofre:salvar() and loja.valor == nil, "deveria falhar")
		esperar(cofre:ver().pontos == 100, "o ganho não pode sumir da tela")
		cofre:somar(Regras.daRodada(20, 1, true))
		esperar(cofre:salvar(), "deveria salvar agora")
		esperar(loja.valor.pontos == 120 and loja.valor.rodadas == 2, "perdeu pontos")
	end

	casos["progresso: gravou mas a resposta se perdeu, não soma duas vezes"] = function()
		local loja = lojaFalsa(nil)
		local cofre = abrir(loja)
		cofre:carregar()
		loja.falharDepois = 2
		cofre:somar(Regras.daRodada(100, 4, true))
		esperar(cofre:salvar(), "deveria terminar bem")
		esperar(loja.valor.pontos == 100 and loja.valor.rodadas == 1, `somou de novo: {loja.valor.pontos}`)
	end

	casos["progresso: dois servidores ao mesmo tempo não se apagam"] = function()
		local loja = lojaFalsa(nil)
		local a, b = abrir(loja), abrir(loja)
		a:carregar()
		b:carregar()
		a:somar(Regras.daRodada(300, 9, true))
		b:somar(Regras.daRodada(40, 2, true))
		esperar(a:salvar() and b:salvar(), "salvar")
		esperar(loja.valor.pontos == 340 and loja.valor.recorde == 300 and loja.valor.rodadas == 2, "um apagou o outro")
	end

	casos["progresso: dados que não entende ficam intactos"] = function()
		for nome, valor in
			{
				["versão nova"] = { versao = 2, recorde = 5 },
				["texto"] = "oi",
				["negativo"] = { versao = 1, recorde = -1 },
				["NaN"] = { versao = 1, pontos = 0 / 0 },
			} :: { [string]: any }
		do
			local loja = lojaFalsa(valor)
			local cofre = abrir(loja)
			esperar(not cofre:carregar(), `deveria recusar: {nome}`)
			cofre:somar(Regras.daRodada(10, 1, true))
			esperar(not cofre:salvar(), `não deveria salvar: {nome}`)
			esperar(loja.valor == valor and loja.gravacoes == 0, `gravou por cima: {nome}`)
		end
	end

	casos["progresso: a lista de pacotes não cresce para sempre"] = function()
		local loja = lojaFalsa(nil)
		local cofre = abrir(loja)
		for _ = 1, 12 do
			cofre:somar(Regras.daRodada(1, 0, true))
			cofre:salvar()
		end
		esperar(#loja.valor.lotes == 5 and loja.valor.pontos == 12, "lotes")
	end

	return casos
end
