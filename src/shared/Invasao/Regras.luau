--!strict
-- Regras do dano, da rodada e do placar (M04). Módulo PURO: sem APIs do Roblox, testado com Lune.

export type Linha = { nome: string, pontos: number, predios: number }

local Regras = {}

function Regras.validar(config: any): (boolean, string?)
	for _, campo in { "tirosPorSegundo", "alcanceTiro", "alturaMira", "duracaoRodada", "duracaoPlacar" } do
		local valor = config[campo]
		if type(valor) ~= "number" or not (valor > 0 and valor < math.huge) then
			return false, `{campo} deve ser um número positivo`
		end
	end
	return true, nil
end

-- Devolve a vida que sobrou e se caiu agora. Quem já estava com 0 não cai de novo.
function Regras.danificar(vida: number, dano: number): (number, boolean)
	if vida <= 0 then
		return 0, false
	end
	local nova = math.max(0, vida - dano)
	return nova, nova == 0
end

-- Fases: Esperando (ninguém escolheu OVNI), Jogando e Placar.
-- Devolve a fase nova e quando ela termina, ou nil se ainda não é hora de mudar.
function Regras.proximaFase(
	fase: string,
	terminaEm: number,
	agora: number,
	temJogador: boolean,
	prediosRestantes: number,
	config: any
): (string?, number)
	if fase == "Jogando" then
		if agora >= terminaEm or prediosRestantes <= 0 then
			return "Placar", agora + config.duracaoPlacar
		end
		return nil, terminaEm
	end
	if fase == "Placar" and agora < terminaEm then
		return nil, terminaEm
	end
	if temJogador then
		return "Jogando", agora + config.duracaoRodada
	end
	if fase == "Placar" then
		return "Esperando", 0
	end
	return nil, terminaEm
end

function Regras.ordenarPlacar(linhas: { Linha }): { Linha }
	local ordenadas = table.clone(linhas)
	table.sort(ordenadas, function(a, b)
		if a.pontos ~= b.pontos then
			return a.pontos > b.pontos
		end
		if a.predios ~= b.predios then
			return a.predios > b.predios
		end
		return a.nome < b.nome
	end)
	return ordenadas
end

function Regras.relogio(segundos: number): string
	local inteiros = math.max(0, math.ceil(segundos))
	return string.format("%d:%02d", inteiros // 60, inteiros % 60)
end

return Regras
