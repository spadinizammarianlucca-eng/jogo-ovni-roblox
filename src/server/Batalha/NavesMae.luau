--!strict
-- A batalha das naves-mãe (M24): quando acontece, em quem atiram, o laser e a queda. Só no servidor.
-- O cliente desenha lendo os atributos de ReplicatedStorage.Rodada (ver Shared/Efeitos/NavesMae):
--   MaeFase (vazio = não está), MaeDesde (quando a fase começou), MaeDefesa (id da equipe que estava perdendo),
--   MaeLugarDefesa, MaeLugarAtaque, MaeVida (a da nave do ataque, de 0 a 1) e MaeSalva (a da defesa venceu).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Invasao.Alvos)
local Combate = require(script.Parent.Combate)
local Config = require(ReplicatedStorage.Shared.Config.NavesMae)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local Naves = require(script.Parent.Naves)
local Regras = require(ReplicatedStorage.Shared.Batalha.NavesMae)
local Robos = require(script.Parent.Robos)

assert(Regras.validar(Config))

local TAG_ALVO = "AlvoCidade"
local INTERVALO_LASER = 0.25

local NavesMae = {}

local sorte = Random.new()
local estado: Instance
local efeito: UnreliableRemoteEvent
local soCidade = RaycastParams.new()
soCidade.FilterType = Enum.RaycastFilterType.Include

local comecou, termina = 0, 0
local jogando, jaVeio = false, false

local fase, desde = "", 0
local defesa: any, ataque: any = nil, nil
local lugarDefesa, lugarAtaque = CFrame.identity, CFrame.identity
-- A nave do ataque, enquanto pode ser destruída.
local gigante: Naves.Nave? = nil
local torresEm: { number } = {}
local laserEm, soltas = 0, 0
local bateu, salva = false, false

local function noMundo(equipe: any, lugar: CFrame, medida: { number }): Vector3
	local dados = Config.naves[equipe.id]
	return lugar * (Vector3.new(table.unpack(medida)) * dados.escala)
end

local function tirarGigante()
	if gigante then
		gigante.personagem:Destroy()
	end
	gigante = nil
	Naves.gigante = nil
end

local function mudar(nova: string, agora: number)
	fase, desde = nova, agora
	estado:SetAttribute("MaeDesde", agora)
	estado:SetAttribute("MaeFase", nova)
end

local function sumir()
	tirarGigante()
	mudar("", 0)
end

local function aparecer(equipe: any, outra: any, agora: number)
	jaVeio = true
	defesa, ataque = equipe, outra
	soltas, laserEm, bateu, salva = 0, 0, false, false
	-- Uma torre de cada vez, para os tiros não saírem juntos.
	for n in Config.naves[equipe.id].torres do
		torresEm[n] = n * Config.intervaloTiro / 3
	end
	local angulo = sorte:NextNumber(0, 2 * math.pi)
	local onde = Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * Config.distanciaDoCentro
	local alto = Vector3.yAxis * Config.altura
	lugarDefesa = CFrame.lookAt(alto + onde, alto - onde)
	lugarAtaque = CFrame.lookAt(alto - onde, alto + onde)
	estado:SetAttribute("MaeDefesa", equipe.id)
	estado:SetAttribute("MaeLugarDefesa", lugarDefesa)
	estado:SetAttribute("MaeLugarAtaque", lugarAtaque)
	estado:SetAttribute("MaeVida", 1)
	estado:SetAttribute("MaeSalva", false)
	mudar("Chegando", agora)
end

-- Quem voa rápido escapa: o erro cresce com a velocidade do alvo.
local function atirar(boca: Vector3, ate: Vector3, rapidez: number, inimigas: { Naves.Nave })
	local erro = math.rad(Config.erroGraus * (1 + rapidez * Config.erroPorVelocidade)) * math.sqrt(sorte:NextNumber())
	local giro = CFrame.Angles(0, 0, sorte:NextNumber(0, 2 * math.pi)) * CFrame.Angles(erro, 0, 0)
	local caminho = (CFrame.lookAlong(Vector3.zero, ate) * giro).LookVector * Config.alcance
	local batida = workspace:Raycast(boca, caminho, soCidade)
	local fim = if batida then batida.Position else boca + caminho
	local tocada, ponto = Combate.noCaminho(inimigas, boca, fim - boca)
	efeito:FireAllClients(boca, if tocada then ponto else fim, defesa.id)
	local autor: Naves.Autor = { equipe = defesa }
	if tocada then
		Combate.ferir(tocada, Config.danoNave, autor, ponto)
	elseif batida then
		Alvos.acertar(autor, { batida.Instance :: BasePart }, Config.danoPredio, fim)
	end
end

-- Cada torre mira numa nave diferente: ninguém leva os três tiros. A dos invasores também ataca prédios.
local function usarTorres(t: number)
	local inimigas: { Naves.Nave }? = nil
	local miradas: { [BasePart]: boolean } = {}
	for n, medida in Config.naves[defesa.id].torres do
		if t < torresEm[n] then
			continue
		end
		torresEm[n] = t + Config.intervaloTiro
		local lista = inimigas or Naves.inimigas(defesa)
		inimigas = lista
		local boca = noMundo(defesa, lugarDefesa, medida)
		local alvo: BasePart?, menor = nil, Config.alcance
		for _, nave in lista do
			local ate = nave.raiz.Position - boca
			if
				ate.Magnitude < menor
				and not miradas[nave.raiz]
				and Naves.visivel(nave)
				and not workspace:Raycast(boca, ate, soCidade)
			then
				alvo, menor = nave.raiz, ate.Magnitude
			end
		end
		if alvo then
			miradas[alvo] = true
			atirar(boca, alvo.Position - boca, alvo.AssemblyLinearVelocity.Magnitude, lista)
		elseif defesa.atacaCidade then
			local todos = CollectionService:GetTagged(TAG_ALVO)
			if #todos > 0 then
				local predio = todos[sorte:NextInteger(1, #todos)] :: BasePart
				atirar(boca, predio.Position - boca, 0, lista)
			end
		end
	end
end

local function abrirGigante()
	local jogadores = 0
	for _, jogador in Players:GetPlayers() do
		if jogador.Character and jogador.Team and jogador.Team:GetAttribute("Id") == defesa.id then
			jogadores += 1
		end
	end
	-- Só contas: o cliente desenha a nave sozinho, então esta não precisa ir para o workspace.
	local modelo = Instance.new("Model")
	local raiz = Instance.new("Part")
	raiz.Anchored = true
	raiz.CFrame = lugarAtaque
	raiz.Parent = modelo
	local humanoide = Instance.new("Humanoid")
	humanoide.MaxHealth = Regras.vida(Config, jogadores)
	humanoide.Health = humanoide.MaxHealth
	humanoide.Parent = modelo
	gigante = {
		personagem = modelo,
		raiz = raiz,
		humanoide = humanoide,
		classe = nil,
		equipe = ataque,
		raio = Config.naves[ataque.id].raio,
		pontos = Config.pontosSalvar,
	}
	Naves.gigante = gigante
end

local function evacuar(t: number)
	local enxame = table.clone(Config.enxame) :: any
	enxame.classe = Config.naves[ataque.id].enxame
	while soltas < Regras.soltas(Config, t) do
		soltas += 1
		-- Saem por baixo, uma de cada lado.
		local lado = if soltas % 2 == 0 then 1 else -1
		local saida = lugarAtaque * CFrame.new(lado * 45, -40, -30 + 12 * soltas)
		Robos.soltar(ataque, enxame, saida)
	end
end

local function dispararLaser(t: number)
	if t < Config.carregarLaser or t < laserEm then
		return
	end
	laserEm = t + INTERVALO_LASER
	local boca = noMundo(ataque, lugarAtaque, Config.naves[ataque.id].boca)
	for _, nave in Naves.inimigas(ataque) do
		local tocada, ponto = Combate.noCaminho({ nave }, boca, lugarDefesa.Position - boca, nil, Config.raioDoLaser)
		if tocada then
			Combate.ferir(tocada, Config.danoDoLaser * INTERVALO_LASER, { equipe = ataque }, ponto)
		end
	end
end

local function esmagar()
	bateu = true
	local onde = (if salva then lugarAtaque else lugarDefesa).Position
	local perto = {}
	for _, predio in CollectionService:GetTagged(TAG_ALVO) do
		if predio:IsA("BasePart") then
			local ate = predio.Position - onde
			if Vector2.new(ate.X, ate.Z).Magnitude <= Config.raioDaQueda then
				table.insert(perto, predio)
			end
		end
	end
	Alvos.derrubar(perto, Vector3.new(onde.X, 0, onde.Z))
end

-- A equipe que está perdendo por bastante, e a outra.
local function quemPrecisa(agora: number): (any, any)
	local pontos = Combate.pontos()
	for n, equipe in Equipes do
		local outra = Equipes[3 - n]
		local atras = pontos[outra.id] - pontos[equipe.id]
		if Regras.deveVir(Config, equipe.id, atras, agora - comecou, termina - agora) then
			return equipe, outra
		end
	end
	return nil, nil
end

function NavesMae.iniciar(cidade: Instance, pasta: Instance)
	estado = pasta
	soCidade.FilterDescendantsInstances = { cidade }
	-- Só desenho: se um aviso se perder na internet, não tem problema.
	efeito = Instance.new("UnreliableRemoteEvent")
	efeito.Name = "EfeitoMae"
	efeito.Parent = ReplicatedStorage
	sumir()

	RunService.Heartbeat:Connect(function()
		if not jogando then
			return
		end
		local agora = workspace:GetServerTimeNow()
		if fase == "" then
			-- Nunca junto com o cargueiro.
			if not jaVeio and estado:GetAttribute("CargueiroFase") == "" then
				local equipe, outra = quemPrecisa(agora)
				if equipe then
					aparecer(equipe, outra, agora)
				end
			end
			return
		end
		local t = agora - desde
		local destruida = gigante ~= nil and gigante.humanoide.Health <= 0
		local proxima = Regras.proxima(Config, fase, t, destruida)
		if proxima then
			if proxima == "Evacuando" then
				abrirGigante()
			elseif fase == "Evacuando" then
				salva = destruida
				estado:SetAttribute("MaeSalva", salva)
				tirarGigante()
			end
			mudar(proxima, agora)
			t = 0
			torresEm = { 0, 0.2, 0.4 }
		end
		if fase == "Protegendo" or fase == "Rival" or fase == "Evacuando" then
			usarTorres(t)
		end
		if fase == "Evacuando" and gigante then
			evacuar(t)
			estado:SetAttribute("MaeVida", gigante.humanoide.Health / gigante.humanoide.MaxHealth)
		elseif fase == "Laser" then
			dispararLaser(t)
		elseif fase == "Queda" and not bateu and t >= Config.segundosCaindo then
			esmagar()
		end
	end)
end

function NavesMae.comecar(agora: number, fim: number)
	comecou, termina = agora, fim
	jogando, jaVeio = true, false
	sumir()
end

function NavesMae.parar()
	jogando = false
	sumir()
end

return NavesMae
