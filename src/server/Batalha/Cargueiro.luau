--!strict
-- O cargueiro gigante dos invasores (M23): quando vem, no que os canhões acertam e o enxame. Só no servidor.
-- O cliente desenha lendo os atributos de ReplicatedStorage.Rodada (ver Shared/Efeitos/Cargueiro):
--   CargueiroFase (vazio = não está), CargueiroDesde, CargueiroLugar e Laser1 a Laser3 (onde cada laser bate; vazio = apagado).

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

type Canhao = { boca: Vector3, mira: Vector3, nave: Naves.Nave?, predio: BasePart?, trocaEm: number }

local Cargueiro = {}

local sorte = Random.new()
local EQUIPE, OUTRA
for _, equipe in Equipes do
	if equipe.atacaCidade then
		EQUIPE = equipe
	else
		OUTRA = equipe
	end
end
local AUTOR: Naves.Autor = { equipe = EQUIPE }

local estado: Instance
local soCidade = RaycastParams.new()
soCidade.FilterType = Enum.RaycastFilterType.Include

local comecou, termina = 0, 0
local jogando = false
-- Quantas vezes já veio nesta rodada, e quando foi embora.
local vieram, foiEm = 0, 0
-- Quando ele apareceu, ou nil.
local desde: number? = nil
local lugar = CFrame.identity
local canhoes: { Canhao } = {}
local danoEm, avisoEm, soltas = 0, 0, 0

local function tabela(v: Vector3): Regras.Vetor
	return { x = v.X, y = v.Y, z = v.Z }
end

local function noMundo(medida: { number }): Vector3
	return lugar * (Vector3.new(table.unpack(medida)) * Config.escala)
end

local function apagarLasers()
	for n in Config.canhoes do
		estado:SetAttribute(`Laser{n}`, nil)
	end
end

local function sumir()
	desde = nil
	apagarLasers()
	estado:SetAttribute("CargueiroFase", "")
end

local function aparecer(agora: number)
	vieram += 1
	desde = agora
	danoEm, avisoEm, soltas = 0, 0, 0
	local angulo = sorte:NextNumber(0, 2 * math.pi)
	local onde = Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * Config.distanciaDoCentro
		+ Vector3.yAxis * Config.altura
	lugar = CFrame.lookAt(onde, Vector3.new(0, onde.Y, 0))
	table.clear(canhoes)
	for n, medida in Config.canhoes do
		-- A mira começa na rua, um pouco à frente da nave.
		local boca = noMundo(medida)
		local mira = Vector3.new(boca.X, 0, boca.Z) + lugar.LookVector * 90
		canhoes[n] = { boca = boca, mira = mira, trocaEm = 0 }
	end
	estado:SetAttribute("CargueiroLugar", lugar)
	estado:SetAttribute("CargueiroDesde", agora)
	estado:SetAttribute("CargueiroFase", "Chegando")
end

local function semVista(canhao: Canhao, nave: Naves.Nave): boolean
	return workspace:Raycast(canhao.boca, nave.raiz.Position - canhao.boca, soCidade) ~= nil
end

-- O canhão do meio ataca prédios; os dos lados preferem naves, cada um uma diferente.
local function escolher(n: number, canhao: Canhao, inimigas: { Naves.Nave })
	canhao.nave, canhao.predio = nil, nil
	if n > 1 then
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
	if not canhao.nave then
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

local function dispararLasers(dt: number, agora: number)
	local inimigas = Naves.inimigas(EQUIPE)
	local machuca = agora >= danoEm
	local avisa = agora >= avisoEm
	if machuca then
		danoEm = agora + Config.intervaloDano
	end
	if avisa then
		avisoEm = agora + SEGUNDOS_AVISO
	end
	for n, canhao in canhoes do
		local nave, predio = canhao.nave, canhao.predio
		local serve = if nave
			then nave.raiz.Parent ~= nil and nave.humanoide.Health > 0 and Naves.visivel(nave)
			else predio ~= nil and Alvos.dePe(predio)
		if not serve or agora >= canhao.trocaEm then
			canhao.trocaEm = agora + Config.trocaAlvo
			escolher(n, canhao, inimigas)
			nave, predio = canhao.nave, canhao.predio
		end
		local alvo = if nave then nave.raiz.Position elseif predio then predio.Position else canhao.mira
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
				Combate.ferir(tocada, Config.danoNave * Config.intervaloDano, AUTOR, fim)
			elseif batida then
				local parte = batida.Instance :: BasePart
				Alvos.acertar(AUTOR, { parte }, Config.danoPredio * Config.intervaloDano, fim)
			end
		end
		if avisa then
			estado:SetAttribute(`Laser{n}`, fim)
		end
	end
end

local function soltarEnxame(t: number)
	local enxame = Config.enxame
	while soltas < Regras.soltas(Config, t) do
		soltas += 1
		local portao = Config.portoes[(soltas - 1) % #Config.portoes + 1]
		-- Uma na frente e outra atrás, para não saírem uma dentro da outra.
		local frente = lugar.LookVector * (if soltas % 4 < 2 then 14 else -14)
		Robos.soltar(EQUIPE, enxame, CFrame.new(noMundo(portao) + frente) * lugar.Rotation)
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
			local pontos = Combate.pontos()
			local atras = pontos[OUTRA.id] - pontos[EQUIPE.id]
			-- Nunca no meio da batalha das naves-mãe (M24); com o destroço no chão, pode.
			local mae = estado:GetAttribute("MaeFase")
			local livre = mae == "" or mae == "Destroco"
			if livre and Regras.deveVir(Config, atras, agora - comecou, termina - agora, vieram, agora - foiEm) then
				aparecer(agora)
			end
			return
		end
		local fase, t = Regras.fase(Config, agora - desde)
		if not fase then
			foiEm = agora
			sumir()
			return
		end
		if estado:GetAttribute("CargueiroFase") ~= fase then
			apagarLasers()
			estado:SetAttribute("CargueiroFase", fase)
		end
		if fase == "Canhoes" and t >= Config.carregar then
			dispararLasers(dt, agora)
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
