--!strict
-- Os cargueiros gigantes das duas equipes (M23, M27): quando vêm, no que os canhões acertam e o enxame. Só no servidor.
-- O cliente desenha lendo os atributos de ReplicatedStorage.Rodada (ver Shared/Efeitos/Cargueiro):
--   CargueiroFase (vazio = não estão) e CargueiroDesde valem para os dois. Cada um tem CargueiroLugar<equipe> e
--   Laser<equipe>1 a Laser<equipe>3 (onde cada laser bate; vazio = apagado).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Invasao.Alvos)
local Combate = require(script.Parent.Combate)
local Config = require(ReplicatedStorage.Shared.Config.Cargueiro)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local Naves = require(script.Parent.Naves)
local Regras = require(ReplicatedStorage.Shared.Batalha.Cargueiro)
local Robos = require(script.Parent.Robos)

assert(Regras.validar(Config))

local TAG_ALVO = "AlvoCidade"
-- De quanto em quanto tempo os clientes recebem a ponta dos lasers.
local SEGUNDOS_AVISO = 0.1
-- De quanto em quanto tempo um canhão sem alvo procura outro.
local SEGUNDOS_PROCURA = 0.3

type Canhao = { boca: Vector3, mira: Vector3, nave: Naves.Nave?, predio: BasePart?, trocaEm: number }
type Gigante = { equipe: any, dados: any, enxame: any, lugar: CFrame, canhoes: { Canhao } }

local Cargueiro = {}

local sorte = Random.new()
local estado: Instance
local soCidade = RaycastParams.new()
soCidade.FilterType = Enum.RaycastFilterType.Include

local comecou, termina = 0, 0
local jogando = false
-- Quantas vezes já veio nesta rodada.
local vieram = 0
-- Quando eles apareceram, ou nil.
local desde: number? = nil
local gigantes: { Gigante } = {}
for n, equipe in Equipes do
	local enxame = table.clone(Config.enxame) :: any
	enxame.classe = Config.naves[equipe.id].enxame
	gigantes[n] = {
		equipe = equipe,
		dados = Config.naves[equipe.id],
		enxame = enxame,
		lugar = CFrame.identity,
		canhoes = {},
	}
end
local danoEm, avisoEm, soltas = 0, 0, 0

local function tabela(v: Vector3): Regras.Vetor
	return { x = v.X, y = v.Y, z = v.Z }
end

local function noMundo(gigante: Gigante, medida: { number }): Vector3
	return gigante.lugar * (Vector3.new(table.unpack(medida)) * gigante.dados.escala)
end

local function apagarLasers()
	for _, gigante in gigantes do
		for n in gigante.dados.canhoes do
			estado:SetAttribute(`Laser{gigante.equipe.id}{n}`, nil)
		end
	end
end

local function sumir()
	desde = nil
	apagarLasers()
	estado:SetAttribute("CargueiroFase", "")
end

local function aparecer(agora: number)
	vieram += 1
	Robos.recolher()
	desde = agora
	danoEm, avisoEm, soltas = 0, 0, 0
	local angulo = sorte:NextNumber(0, 2 * math.pi)
	for i, gigante in gigantes do
		-- Um de cada lado da cidade.
		local lado = angulo + (i - 1) * math.pi
		local onde = Vector3.new(math.cos(lado), 0, math.sin(lado)) * Config.distanciaDoCentro
			+ Vector3.yAxis * Config.altura
		gigante.lugar = CFrame.lookAt(onde, Vector3.new(0, onde.Y, 0))
		table.clear(gigante.canhoes)
		for n, medida in gigante.dados.canhoes do
			-- A mira começa na rua, um pouco à frente da nave.
			local boca = noMundo(gigante, medida)
			local mira = Vector3.new(boca.X, 0, boca.Z) + gigante.lugar.LookVector * 90
			gigante.canhoes[n] = { boca = boca, mira = mira, trocaEm = 0 }
		end
		estado:SetAttribute(`CargueiroLugar{gigante.equipe.id}`, gigante.lugar)
	end
	estado:SetAttribute("CargueiroDesde", agora)
	estado:SetAttribute("CargueiroFase", "Chegando")
end

local function semVista(canhao: Canhao, nave: Naves.Nave): boolean
	return workspace:Raycast(canhao.boca, nave.raiz.Position - canhao.boca, soCidade) ~= nil
end

-- Nos invasores, o canhão do meio ataca prédios e os dos lados preferem naves. Na Terra, os três só atacam naves.
-- Cada canhão escolhe uma nave diferente.
local function escolher(gigante: Gigante, n: number, canhao: Canhao, inimigas: { Naves.Nave })
	local canhoes, atacaCidade = gigante.canhoes, gigante.equipe.atacaCidade
	canhao.nave, canhao.predio = nil, nil
	if n > 1 or not atacaCidade then
		local menor = Config.alcance
		for _, nave in inimigas do
			local ocupada = false
			for _, outro in canhoes do
				ocupada = ocupada or (outro ~= canhao and outro.nave ~= nil and outro.nave.raiz == nave.raiz)
			end
			local distancia = (nave.raiz.Position - canhao.boca).Magnitude
			if not ocupada and distancia < menor and Naves.visivel(nave) and not semVista(canhao, nave) then
				canhao.nave, menor = nave, distancia
			end
		end
	end
	if atacaCidade and not canhao.nave then
		-- O mais perto da mira, entre alguns sorteados: assim o laser não atravessa a cidade toda.
		local todos = CollectionService:GetTagged(TAG_ALVO)
		local menor = math.huge
		for _ = 1, math.min(#todos, 12) do
			local predio = todos[sorte:NextInteger(1, #todos)] :: BasePart
			local distancia = (predio.Position - canhao.mira).Magnitude
			if distancia < menor then
				canhao.predio, menor = predio, distancia
			end
		end
	end
end

local function dispararLasers(gigante: Gigante, dt: number, agora: number, machuca: boolean, avisa: boolean)
	local equipe = gigante.equipe
	local inimigas = Naves.inimigas(equipe)
	local autor: Naves.Autor = { equipe = equipe }
	for n, canhao in gigante.canhoes do
		local nave, predio = canhao.nave, canhao.predio
		local serve = if nave
			then nave.raiz.Parent ~= nil and nave.humanoide.Health > 0 and Naves.visivel(nave)
			else predio ~= nil and Alvos.dePe(predio)
		local perdeu = not serve and (nave ~= nil or predio ~= nil)
		if perdeu or agora >= canhao.trocaEm then
			escolher(gigante, n, canhao, inimigas)
			nave, predio = canhao.nave, canhao.predio
			canhao.trocaEm = agora + if nave or predio then Config.trocaAlvo else SEGUNDOS_PROCURA
		end
		if not nave and not predio then
			-- Ninguém para acertar: o laser apaga.
			if avisa then
				estado:SetAttribute(`Laser{equipe.id}{n}`, nil)
			end
			continue
		end
		local alvo = if nave then nave.raiz.Position else (predio :: BasePart).Position
		local m = Regras.mirar(tabela(canhao.mira), tabela(alvo), Config.velocidadeMira * dt)
		canhao.mira = Vector3.new(m.x, m.y, m.z)

		local caminho = (canhao.mira - canhao.boca).Unit * Config.alcance
		local batida = workspace:Raycast(canhao.boca, caminho, soCidade)
		local fim = if batida then batida.Position else canhao.boca + caminho
		local tocada, ponto = Combate.noCaminho(inimigas, canhao.boca, fim - canhao.boca, nil, Config.raioLaser)
		if tocada then
			fim = ponto
		end
		if machuca then
			if tocada then
				Combate.ferir(tocada, Config.danoNave * Config.intervaloDano, autor, fim)
			elseif batida and equipe.atacaCidade then
				local parte = batida.Instance :: BasePart
				Alvos.acertar(autor, { parte }, Config.danoPredio * Config.intervaloDano, fim)
			end
		end
		if avisa then
			estado:SetAttribute(`Laser{equipe.id}{n}`, fim)
		end
	end
end

local function soltarEnxame(t: number)
	while soltas < Regras.soltas(Config, t) do
		soltas += 1
		for _, gigante in gigantes do
			local portoes, lugar = gigante.dados.portoes, gigante.lugar
			local portao = portoes[(soltas - 1) % #portoes + 1]
			-- Uma na frente e outra atrás, para não saírem uma dentro da outra.
			local frente = lugar.LookVector * (if soltas % 4 < 2 then 14 else -14)
			Robos.soltar(gigante.equipe, gigante.enxame, CFrame.new(noMundo(gigante, portao) + frente) * lugar.Rotation)
		end
	end
end

function Cargueiro.iniciar(cidade: Instance, pasta: Instance)
	estado = pasta
	soCidade.FilterDescendantsInstances = { cidade }
	estado:SetAttribute("CargueiroFase", "")

	RunService.Heartbeat:Connect(function(dt)
		if not jogando then
			return
		end
		local agora = workspace:GetServerTimeNow()
		if not desde then
			-- Nunca no meio da batalha das naves-mãe (M24); com o destroço no chão, pode.
			local mae = estado:GetAttribute("MaeFase")
			local livre = mae == "" or mae == "Destroco"
			if livre and Regras.deveVir(Config, agora - comecou, termina - agora, vieram) then
				aparecer(agora)
			end
			return
		end
		local fase, t = Regras.fase(Config, agora - desde)
		if not fase then
			sumir()
			return
		end
		if estado:GetAttribute("CargueiroFase") ~= fase then
			apagarLasers()
			estado:SetAttribute("CargueiroFase", fase)
		end
		if fase == "Canhoes" and t >= Config.carregar then
			local machuca, avisa = agora >= danoEm, agora >= avisoEm
			if machuca then
				danoEm = agora + Config.intervaloDano
			end
			if avisa then
				avisoEm = agora + SEGUNDOS_AVISO
			end
			for _, gigante in gigantes do
				dispararLasers(gigante, dt, agora, machuca, avisa)
			end
		elseif fase == "Portoes" then
			soltarEnxame(t)
		end
	end)
end

function Cargueiro.comecar(agora: number, fim: number)
	comecou, termina = agora, fim
	jogando, vieram = true, 0
	sumir()
end

function Cargueiro.parar()
	jogando = false
	sumir()
end

return Cargueiro
