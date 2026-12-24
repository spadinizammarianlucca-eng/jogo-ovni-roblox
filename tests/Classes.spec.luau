local Classes = require("../src/shared/Config/Classes")
local ConfigCidade = require("../src/shared/Config/Cidade")
local ConfigVoo = require("../src/shared/Config/Voo")
local Equipes = require("../src/shared/Config/Equipes")
local Fisica = require("../src/shared/Voo/Fisica")
local Layout = require("../src/shared/Cidade/Layout")
local Modelos = require("../src/shared/Config/Modelos")
local Regras = require("../src/shared/Classes/Regras")
local Trajetoria = require("../src/shared/Poderes/Trajetoria")

local DT = 1 / 60

local function v(x: number, y: number, z: number)
	return { x = x, y = y, z = z }
end

local function distancia(a, b): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end

local function copiar(t: any): any
	if type(t) ~= "table" then
		return t
	end
	local c = {}
	for k, valor in t do
		c[k] = copiar(valor)
	end
	return c
end

return function(esperar)
	local casos = {}

	casos["classes: configuração padrão é válida"] = function()
		local ok, erro = Regras.validar(Classes)
		esperar(ok, tostring(erro))
	end

	casos["classes: configuração ruim é recusada"] = function()
		local estragos = {
			["id repetido"] = function(c)
				c[2].id = c[1].id
			end,
			["vida zero"] = function(c)
				c[1].vida = 0
			end,
			["velocidade NaN"] = function(c)
				c[1].velocidade = 0 / 0
			end,
			["poder desconhecido"] = function(c)
				c[1].poder.tipo = "Nada"
			end,
			["sem recarga"] = function(c)
				c[1].poder.recarga = nil
			end,
			["sem tiro"] = function(c)
				c[1].tiro = nil
			end,
			["laser sem dano"] = function(c)
				Regras.porId(c, "Recruta").poder.dano = nil
			end,
			["laser sem alcance"] = function(c)
				Regras.porId(c, "Recruta").poder.alcance = nil
			end,
		}
		for nome, estragar in estragos do
			local c = copiar(Classes)
			estragar(c)
			esperar(not Regras.validar(c), `deveria recusar: {nome}`)
		end
		esperar(not Regras.validar({}), "deveria recusar lista vazia")
	end

	casos["classes: procurar por id"] = function()
		esperar(Regras.porId(Classes, "Recruta").id == "Recruta", "Recruta não encontrado")
		for _, ruim in { "recruta", "", 1, {}, false } :: { any } do
			esperar(Regras.porId(Classes, ruim) == nil, `{ruim} não deveria existir`)
		end
		esperar(Regras.porId(Classes, nil) == nil, "nil não deveria existir")
	end

	casos["classes: todas têm nome, grupo e modelo completo"] = function()
		for _, classe in Classes do
			esperar(type(classe.nome) == "string" and #classe.nome <= 12, `{classe.id}: nome`)
			esperar(type(classe.listras) == "number", `{classe.id}: listras`)
			for _, parte in { "Escuro", "Metal", "Luz" } do
				local dados = Modelos[classe.id] and Modelos[classe.id][parte]
				esperar(dados, `{classe.id} sem a parte {parte}`)
				esperar(type(dados.malha) == "number" and dados.malha > 0, `{classe.id} {parte}: malha`)
				for eixo = 1, 3 do
					local tamanho, centro = dados.tamanho[eixo], dados.centro[eixo]
					esperar(tamanho > 0 and math.abs(centro) + tamanho / 2 <= 10, `{classe.id} {parte}: grande demais`)
				end
			end
		end
	end

	casos["classes: exclusivos e naves da Terra têm cor de blindagem própria"] = function()
		local quantos = 0
		for _, classe in Classes do
			local propria = classe.exclusivo == true or classe.equipe == "Terra"
			esperar(propria == (classe.casco ~= nil), `{classe.id}: falta ou sobra a cor do casco`)
			quantos += if classe.exclusivo then 1 else 0
			if classe.casco then
				for canal = 1, 3 do
					local valor = classe.casco[canal]
					esperar(valor >= 0 and valor <= 255, `{classe.id}: cor do casco`)
				end
			end
		end
		esperar(quantos == 4, `são {quantos} exclusivos`)
	end

	casos["equipes: configuração válida, com 30 OVNIs e 6 naves da Terra"] = function()
		local ok, erro = Regras.validarEquipes(Equipes, Classes)
		esperar(ok, tostring(erro))
		local quantas = { Invasores = 0, Terra = 0 }
		for _, classe in Classes do
			local id = Regras.equipeDe(Equipes, classe).id
			quantas[id] += 1
			esperar(id ~= "Terra" or (classe.listras == 0 and not classe.exclusivo), `{classe.id}: grupo errado`)
		end
		esperar(quantas.Invasores == 30, `são {quantas.Invasores} invasores`)
		esperar(quantas.Terra == 6, `são {quantas.Terra} naves da Terra`)
		esperar(Regras.porId(Equipes, "Invasores").atacaCidade, "os Invasores atacam a cidade")
		esperar(not Regras.porId(Equipes, "Terra").atacaCidade, "a Terra defende a cidade")
	end

	casos["equipes: configuração ruim é recusada"] = function()
		local classes = copiar(Classes)
		classes[1].equipe = "Marte"
		esperar(not Regras.validarEquipes(Equipes, classes), "equipe que não existe")
		local equipes = copiar(Equipes)
		equipes[2].vitrine = "Recruta"
		esperar(not Regras.validarEquipes(equipes, Classes), "vitrine da outra equipe")
	end

	casos["classes: Vigia é o mais rápido, Nave-Mãe a mais resistente e Titã tem o laser mais forte"] = function()
		local naveMae = Regras.porId(Classes, "NaveMae")
		local tita = Regras.porId(Classes, "Tita")
		for _, classe in Classes do
			esperar(classe.velocidade <= Regras.porId(Classes, "Vigia").velocidade, `{classe.id} rápido demais`)
			esperar(classe.vida <= naveMae.vida, `{classe.id} resistente demais`)
			local laser = classe.poder.tipo == "Laser"
			esperar(not laser or classe.poder.dano <= tita.poder.dano, `{classe.id}: laser forte demais`)
		end
	end

	casos["classes: cada uma voa na sua velocidade e não sai do mapa"] = function()
		local limites = Fisica.limitesDoVoo(ConfigVoo, Layout.gerar(ConfigCidade).limites)
		for _, classe in Classes do
			local config = Regras.configDoVoo(ConfigVoo, classe)
			esperar(Fisica.validarConfig(config), `voo do {classe.id} inválido`)
			local vel, pos, maior = v(0, 0, 0), v(-300, 180, 0), 0
			for _ = 1, 60 * 15 do
				vel = Fisica.passo(config, vel, pos, v(1, 1, 0), limites, DT)
				pos = v(pos.x + vel.x * DT, pos.y + vel.y * DT, pos.z + vel.z * DT)
				maior = math.max(maior, vel.x)
				esperar(pos.x <= limites.max.x + 1e-6 and pos.y <= limites.max.y + 1e-6, `{classe.id} saiu do mapa`)
			end
			esperar(math.abs(maior - classe.velocidade) < 1e-6, `{classe.id} chegou a {maior}`)
		end
		esperar(ConfigVoo.velocidadeMax == 80, "a config base não pode ser alterada")
	end

	casos["poder: respeita a recarga e não repete com a tecla segurada"] = function()
		esperar(Regras.podeUsar(true, false, 10, 10), "pronto e apertou agora")
		esperar(not Regras.podeUsar(true, true, 10, 0), "tecla segurada")
		esperar(not Regras.podeUsar(true, false, 9.9, 10), "ainda recarregando")
		esperar(not Regras.podeUsar(false, false, 10, 0), "não apertou")
	end

	casos["laser: escolhe o alvo da mira"] = function()
		local alvos = { v(100, 0, 0), v(0, 0, -100), v(10, 0, -300), v(0, 0, 100) }
		local origem = v(0, 0, 0)
		esperar(Trajetoria.escolherAlvo(origem, v(0, 0, -1), alvos, 350, 45) == 2, "deveria ser o da frente")
		esperar(Trajetoria.escolherAlvo(origem, v(1, 0, 0), alvos, 350, 45) == 1, "deveria ser o da direita")
		esperar(Trajetoria.escolherAlvo(origem, v(0, 1, 0), alvos, 350, 45) == nil, "nada para cima")
		esperar(Trajetoria.escolherAlvo(origem, v(0, 0, -1), alvos, 50, 45) == nil, "nada no alcance")
	end

	casos["laser: persegue e alcança o alvo"] = function()
		local poder = Regras.porId(Classes, "Recruta").poder
		for graus = -poder.cone, poder.cone, 5 do
			for _, longe in { 25, 60, 150, poder.alcance } do
				local rad = math.rad(graus)
				local alvo = v(math.sin(rad) * longe, 0, -math.cos(rad) * longe)
				local pos, direcao, idade = v(0, 0, 0), v(0, 0, -1), 0
				while idade < poder.tempoMax and distancia(pos, alvo) > 1e-6 do
					pos, direcao = Trajetoria.passoLaser(pos, direcao, alvo, poder.velocidade, idade, DT)
					idade += DT
				end
				esperar(distancia(pos, alvo) <= 1e-6, `errou o alvo a {longe} studs e {graus} graus`)
			end
		end
	end

	casos["laser: sem alvo vai reto"] = function()
		local pos = v(0, 0, 0)
		for n = 1, 60 do
			pos = Trajetoria.passoLaser(pos, v(1, 0, 0), nil, 220, n * DT, DT)
		end
		esperar(math.abs(pos.x - 220) < 1e-6 and pos.y == 0 and pos.z == 0, `foi para {pos.x}`)
	end

	casos["bomba: cai com o embalo do OVNI e chega ao chão a tempo"] = function()
		local poder = Regras.porId(Classes, "Cargueiro").poder
		local pos, vel, idade = v(0, ConfigCidade.alturaLimiteVoo, 0), v(50, 0, 0), 0
		while pos.y > 0 do
			pos, vel = Trajetoria.passoBomba(pos, vel, poder.gravidade, DT)
			idade += DT
		end
		esperar(idade < poder.tempoMax, `demorou {idade} segundos`)
		esperar(math.abs(pos.x - 50 * idade) < 1e-6, "perdeu o embalo")
	end

	return casos
end
