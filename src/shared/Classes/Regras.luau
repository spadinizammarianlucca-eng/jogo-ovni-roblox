--!strict
-- Regras das classes de OVNI (M03). Módulo PURO: sem APIs do Roblox, testado com Lune.

local Regras = {}

local NUMEROS_DO_PODER: { [string]: { string } } = {
	Invisivel = { "duracao" },
	Laser = { "dano", "velocidade", "alcance", "cone", "tempoMax" },
	Bomba = { "dano", "gravidade", "raio", "tempoMax" },
}

local function positivo(valor: any): boolean
	return type(valor) == "number" and valor > 0 and valor < math.huge
end

function Regras.validar(classes: any): (boolean, string?)
	if type(classes) ~= "table" or #classes == 0 then
		return false, "precisa de pelo menos uma classe"
	end
	local vistos = {}
	for n, classe in classes do
		local id = classe.id
		if type(id) ~= "string" or id == "" or #id > 50 then
			return false, `classe {n}: id inválido`
		end
		if vistos[id] then
			return false, `classe {id}: id repetido`
		end
		vistos[id] = true
		if not positivo(classe.velocidade) or not positivo(classe.vida) then
			return false, `classe {id}: velocidade e vida devem ser números positivos`
		end
		if type(classe.tiro) ~= "table" or not positivo(classe.tiro.dano) then
			return false, `classe {id}: tiro.dano deve ser um número positivo`
		end
		local poder = classe.poder
		local campos = type(poder) == "table" and NUMEROS_DO_PODER[poder.tipo]
		if not campos then
			return false, `classe {id}: poder desconhecido`
		end
		if not positivo(poder.recarga) then
			return false, `classe {id}: poder.recarga deve ser um número positivo`
		end
		for _, campo in campos do
			if not positivo(poder[campo]) then
				return false, `classe {id}: poder.{campo} deve ser um número positivo`
			end
		end
	end
	return true, nil
end

function Regras.porId(classes: any, id: any): any
	for _, classe in classes do
		if classe.id == id then
			return classe
		end
	end
	return nil
end

-- A equipe de uma classe (M20). Sem equipe marcada, é da primeira: os Invasores.
function Regras.equipeDe(equipes: any, classe: any): any
	return Regras.porId(equipes, classe.equipe) or equipes[1]
end

function Regras.validarEquipes(equipes: any, classes: any): (boolean, string?)
	for _, classe in classes do
		if classe.equipe ~= nil and not Regras.porId(equipes, classe.equipe) then
			return false, `classe {classe.id}: equipe desconhecida`
		end
	end
	for _, equipe in equipes do
		local vitrine = Regras.porId(classes, equipe.vitrine)
		if not vitrine or Regras.equipeDe(equipes, vitrine) ~= equipe then
			return false, `equipe {equipe.id}: a vitrine deve ser uma nave dela`
		end
	end
	return true, nil
end

-- O voo de cada classe é o voo padrão, com tudo mais rápido ou mais lento na mesma proporção.
function Regras.configDoVoo(base: any, classe: any): any
	local proporcao = classe.velocidade / base.velocidadeMax
	local config = table.clone(base)
	config.velocidadeMax = classe.velocidade
	config.velocidadeVerticalMax = base.velocidadeVerticalMax * proporcao
	config.aceleracao = base.aceleracao * proporcao
	return config
end

-- O poder sai só no momento em que a tecla é apertada, e se a recarga já acabou.
function Regras.podeUsar(apertado: boolean, estavaApertado: boolean, agora: number, prontoEm: number): boolean
	return apertado and not estavaApertado and agora >= prontoEm
end

return Regras
