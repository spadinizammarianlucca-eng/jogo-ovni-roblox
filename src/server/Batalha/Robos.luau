--!strict
-- Naves do computador (M21): completam as duas equipes, voam, miram e atiram. Tudo no servidor.
-- Elas usam os mesmos atributos das naves dos jogadores (Classe, Tiros, PoderUsos), então os tiros,
-- os poderes, a vida e as torres funcionam igual. As contas do voo ficam em Shared.Batalha.Regras.

local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Classes = require(ReplicatedStorage.Shared.Config.Classes)
local Combate = require(script.Parent.Combate)
local ConfigBatalha = require(ReplicatedStorage.Shared.Config.Batalha)
local ConfigDefesa = require(ReplicatedStorage.Shared.Config.Defesa)
local ConfigVoo = require(ReplicatedStorage.Shared.Config.Voo)
local Equipes = require(ReplicatedStorage.Shared.Config.Equipes)
local Fisica = require(ReplicatedStorage.Shared.Voo.Fisica)
local Mira = require(script.Parent.Parent.Ovni.Mira)
local Modelo = require(script.Parent.Parent.Ovni.Modelo)
local Naves = require(script.Parent.Naves)
local Pedacos = require(script.Parent.Pedacos)
local Regras = require(ReplicatedStorage.Shared.Batalha.Regras)
local RegrasClasses = require(ReplicatedStorage.Shared.Classes.Regras)
local Tecnologia = require(script.Parent.Tecnologia)
local Vida = require(script.Parent.Parent.Ovni.Vida)

local TAG_ALVO = "AlvoCidade"
local GRUPO = "Robos"
local CONFIG = ConfigBatalha.robo

type Robo = {
	personagem: Model,
	raiz: BasePart,
	reto: AlignOrientation,
	equipe: any,
	classe: any,
	voo: any,
	-- Pelo menos metade dos invasores prefere atacar prédios.
	prefereCidade: boolean,
	naveAlvo: Naves.Nave?,
	predioAlvo: BasePart?,
	-- Pedaço de invasor que ela foi buscar (M22).
	pedaco: BasePart?,
	pensaEm: number,
	atiraEm: number,
	poderEm: number,
	lado: number,
	altura: number,
	-- Navezinha do cargueiro (M23): não conta no tamanho da equipe e não volta.
	enxame: boolean,
	-- Quando ela sai da tela, depois de explodir.
	someEm: number?,
}

local Robos = {}

local sorte = Random.new()
local robos: { Robo } = {}
local ligado = false
local criados = 0
local molde: Model
local pontosDe: { [string]: { Vector3 } } = {}
local limites: Fisica.Limites

local function tabela(v: Vector3): Regras.Vetor
	return { x = v.X, y = v.Y, z = v.Z }
end

-- Os exclusivos são só dos jogadores.
local function sortearClasse(equipe: any): any
	local lista = {}
	for _, classe in Classes do
		if not classe.exclusivo and RegrasClasses.equipeDe(Equipes, classe) == equipe then
			table.insert(lista, classe)
		end
	end
	return lista[sorte:NextInteger(1, #lista)]
end

-- Mantém pelo menos metade da equipe que ataca a cidade em cima dos prédios.
local function vaiParaCidade(equipe: any): boolean
	local total, naCidade = 0, 0
	for _, robo in robos do
		if robo.equipe == equipe and not robo.someEm then
			total += 1
			naCidade += if robo.prefereCidade then 1 else 0
		end
	end
	return equipe.atacaCidade and naCidade * 2 <= total
end

local function montar(equipe: any, classe: any, lugar: CFrame, enxame: any?)
	local personagem = molde:Clone()
	personagem.Name = classe.nome
	Modelo.vestir(personagem, classe)
	local raiz = personagem:FindFirstChild("HumanoidRootPart") :: BasePart
	raiz.CollisionGroup = GRUPO
	raiz:SetAttribute("Classe", classe.id)
	if enxame then
		raiz:SetAttribute("Forca", enxame.forca)
		personagem:ScaleTo(enxame.escala)
		-- São muitas: sem sombra, pesam menos.
		for _, parte in personagem:GetChildren() do
			if parte:IsA("BasePart") then
				parte.CastShadow = false
			end
		end
		local flutuar = raiz:FindFirstChild("Flutuar") :: VectorForce
		flutuar.Force = Vector3.new(0, raiz:GetMass() * workspace.Gravity, 0)
	end
	local humanoide = personagem:FindFirstChildOfClass("Humanoid") :: Humanoid
	Vida.preparar(personagem, humanoide, if enxame then enxame.vida else Tecnologia.vidaMax(classe), 1, not enxame)
	personagem:PivotTo(lugar)
	personagem.Parent = Naves.pasta
	if enxame then
		raiz.AssemblyLinearVelocity = Vector3.yAxis * enxame.subida
	end
	local agora = time()
	table.insert(robos, {
		personagem = personagem,
		raiz = raiz,
		reto = raiz:FindFirstChild("Reto") :: AlignOrientation,
		equipe = equipe,
		classe = classe,
		voo = RegrasClasses.configDoVoo(ConfigVoo, classe),
		prefereCidade = vaiParaCidade(equipe),
		pensaEm = 0,
		enxame = enxame ~= nil,
		atiraEm = agora + sorte:NextNumber(1, 3),
		poderEm = if enxame
			then math.huge
			else agora + sorte:NextNumber(0.5, 1.5) * classe.poder.recarga * CONFIG.recargaPoder,
		lado = if sorte:NextNumber() < 0.5 then -1 else 1,
		altura = sorte:NextNumber(0, 30),
	})
end

local function criar(equipe: any)
	criados += 1
	local pontos = pontosDe[equipe.id]
	local ponto = pontos[criados % #pontos + 1]
		+ Vector3.new(sorte:NextNumber(-45, 45), sorte:NextNumber(-10, 10), sorte:NextNumber(-45, 45))
	montar(equipe, sortearClasse(equipe), CFrame.lookAt(ponto, Vector3.new(0, ponto.Y, 0)))
end

-- Uma navezinha de um cargueiro ou de uma nave-mãe. enxame: a parte "enxame" da Config, mais a classe.
function Robos.soltar(equipe: any, enxame: any, lugar: CFrame)
	montar(equipe, RegrasClasses.porId(Classes, enxame.classe), lugar, enxame)
end

-- As navezinhas que sobraram vão embora: sem isto elas se juntam e o jogo fica lento (M27).
function Robos.recolher()
	for n = #robos, 1, -1 do
		local robo = robos[n]
		if robo.enxame then
			table.remove(robos, n)
			robo.personagem:Destroy()
		end
	end
end

-- Deixa cada equipe do tamanho certo. Quando entra um jogador, sai uma nave do computador.
local function completar()
	local jogadores, dela = {}, {}
	for _, equipe in Equipes do
		jogadores[equipe.id] = 0
		dela[equipe.id] = {}
	end
	for _, jogador in Players:GetPlayers() do
		local id = jogador.Character and jogador.Team and jogador.Team:GetAttribute("Id")
		if id then
			jogadores[id :: string] += 1
		end
	end
	for _, robo in robos do
		if not robo.enxame then
			table.insert(dela[robo.equipe.id], robo)
		end
	end
	for n, equipe in Equipes do
		local outra = Equipes[3 - n]
		local certo = Regras.robos(ConfigBatalha, jogadores[equipe.id], jogadores[outra.id])
		local lista = dela[equipe.id]
		for _ = #lista + 1, certo do
			criar(equipe)
		end
		for sobra = certo + 1, #lista do
			local robo = lista[sobra]
			table.remove(robos, table.find(robos, robo) :: number)
			robo.personagem:Destroy()
		end
	end
end

local function escolherPredio(robo: Robo): BasePart?
	local todos = CollectionService:GetTagged(TAG_ALVO)
	local melhor, menor = nil, math.huge
	-- O mais perto de alguns sorteados: assim as naves não vão todas para o mesmo prédio.
	for _ = 1, math.min(#todos, 6) do
		local predio = todos[sorte:NextInteger(1, #todos)] :: BasePart
		local distancia = (predio.Position - robo.raiz.Position).Magnitude
		if distancia < menor then
			melhor, menor = predio, distancia
		end
	end
	return melhor
end

local function pensar(robo: Robo, inimigas: { Naves.Nave })
	local atacados: { [BasePart]: number } = {}
	for _, outro in robos do
		if outro ~= robo and outro.equipe == robo.equipe and outro.naveAlvo then
			atacados[outro.naveAlvo.raiz] = (atacados[outro.naveAlvo.raiz] or 0) + 1
		end
	end
	local melhor, menor = nil, if robo.prefereCidade then CONFIG.pertoDemais else math.huge
	for _, nave in inimigas do
		local distancia = (nave.raiz.Position - robo.raiz.Position).Magnitude
		if
			distancia < menor
			and Naves.visivel(nave)
			and (atacados[nave.raiz] or 0) < (if nave.jogador then CONFIG.maxNoJogador else CONFIG.maxNoMesmo)
		then
			melhor, menor = nave, distancia
		end
	end
	robo.naveAlvo = melhor
	if melhor or not robo.equipe.atacaCidade then
		robo.predioAlvo = nil
	elseif not robo.predioAlvo or not CollectionService:HasTag(robo.predioAlvo, TAG_ALVO) then
		robo.predioAlvo = escolherPredio(robo)
	end
	robo.pedaco = nil
	if robo.equipe.capturaPedacos then
		-- Só uma por vez, para sobrar pedaço para os jogadores.
		local ocupado = false
		for _, outro in robos do
			ocupado = ocupado or (outro.pedaco ~= nil and outro.pedaco.Parent ~= nil and not outro.someEm)
		end
		robo.pedaco = if ocupado then nil else Pedacos.maisPerto(robo.raiz.Position, CONFIG.alturaMin - 5)
	end
	if sorte:NextNumber() < 0.3 then
		robo.lado = -robo.lado
	end
end

-- atravessar: passa por cima do destino em vez de dar voltas em torno dele.
local function voar(robo: Robo, destino: Vector3, atravessar: boolean, dt: number)
	local raiz = robo.raiz
	local pos, vel = raiz.Position, raiz.AssemblyLinearVelocity
	local acima = if atravessar then 0 else robo.altura
	local altura = math.clamp(destino.Y + acima, CONFIG.alturaMin + acima, CONFIG.alturaMax)
	local distancia = if atravessar then -40 else CONFIG.distancia
	local direcao = Regras.pilotar(tabela(pos), tabela(destino), robo.lado, altura, distancia)
	-- Um empurrão para longe das companheiras, para uma não ficar dentro da outra.
	for _, outro in robos do
		local ate = pos - outro.raiz.Position
		if outro ~= robo and ate.Magnitude < 30 and ate.Magnitude > 0.1 then
			local forca = 1 - ate.Magnitude / 30
			direcao.x += ate.Unit.X * forca
			direcao.z += ate.Unit.Z * forca
		end
	end
	local nova = Fisica.passo(robo.voo, tabela(vel), tabela(pos), direcao, limites, dt)
	raiz.AssemblyLinearVelocity = Vector3.new(nova.x, nova.y, nova.z)

	local olhar = destino - pos
	if olhar.X * olhar.X + olhar.Z * olhar.Z > 1 then
		local frente = raiz.CFrame.LookVector
		local angulo =
			Fisica.virar(math.atan2(-frente.X, -frente.Z), math.atan2(-olhar.X, -olhar.Z), robo.voo.giro / 2, dt)
		robo.reto.CFrame = CFrame.Angles(0, angulo, 0)
	end
end

local function lutar(robo: Robo, destino: Vector3, soCidade: RaycastParams)
	local agora = time()
	local raiz = robo.raiz
	local ate = destino - raiz.Position
	if ate.Magnitude > CONFIG.alcance or ate.Magnitude < 1 then
		return
	end
	local atira, usaPoder = agora >= robo.atiraEm, agora >= robo.poderEm
	if not atira and not usaPoder then
		return
	end
	-- Não gasta tiro numa nave que está atrás de um prédio.
	if robo.naveAlvo and workspace:Raycast(raiz.Position, ate, soCidade) then
		return
	end
	-- Num prédio não precisa errar: ele é grande e está parado.
	local erro = 0
	if robo.naveAlvo then
		local rapidez = robo.naveAlvo.raiz.AssemblyLinearVelocity.Magnitude
		local maximo = CONFIG.erroGraus * (1 + rapidez * CONFIG.erroPorVelocidade)
		erro = math.rad(maximo) * math.sqrt(sorte:NextNumber())
	end
	local giro = CFrame.Angles(0, 0, sorte:NextNumber(0, 2 * math.pi)) * CFrame.Angles(erro, 0, 0)
	Mira.apontar(raiz, (CFrame.lookAlong(Vector3.zero, ate) * giro).LookVector)
	if atira then
		robo.atiraEm = agora + CONFIG.intervaloTiro * sorte:NextNumber(0.8, 1.3)
		raiz:SetAttribute("Tiros", ((raiz:GetAttribute("Tiros") or 0) :: number) + 1)
	end
	if usaPoder then
		local poder = robo.classe.poder
		-- A bomba cai: só serve quando o alvo está quase embaixo.
		if poder.tipo == "Bomba" and Vector2.new(ate.X, ate.Z).Magnitude > poder.raio + 60 then
			return
		end
		robo.poderEm = agora + poder.recarga * CONFIG.recargaPoder * sorte:NextNumber(0.8, 1.3)
		if poder.tipo == "Invisivel" then
			raiz:SetAttribute("PoderAte", agora + poder.duracao)
		end
		raiz:SetAttribute("PoderUsos", ((raiz:GetAttribute("PoderUsos") or 0) :: number) + 1)
	end
end

local function limpar()
	for _, robo in robos do
		robo.personagem:Destroy()
	end
	table.clear(robos)
end

-- cidade: para saber o que tampa a visão. pontos: onde cada equipe nasce. area: até onde dá para voar.
function Robos.iniciar(cidade: Instance, pontos: { [string]: { Vector3 } }, area: Fisica.Limites)
	pontosDe = pontos
	limites = area
	-- Naves do computador não batem em outras naves, só na cidade.
	PhysicsService:RegisterCollisionGroup(GRUPO)
	PhysicsService:CollisionGroupSetCollidable(GRUPO, GRUPO, false)
	PhysicsService:RegisterCollisionGroup(Modelo.GRUPO)
	PhysicsService:CollisionGroupSetCollidable(GRUPO, Modelo.GRUPO, false)
	molde = Modelo.criar()

	local soCidade = RaycastParams.new()
	soCidade.FilterType = Enum.RaycastFilterType.Include
	soCidade.FilterDescendantsInstances = { cidade }

	local contaEm = 0
	RunService.PreSimulation:Connect(function(dt)
		if not ligado then
			return
		end
		local agora = time()
		if agora >= contaEm then
			contaEm = agora + 1
			completar()
		end
		local vivas: { [Instance]: boolean } = {}
		for _, nave in Naves.vivas() do
			vivas[nave.raiz] = true
		end
		for n = #robos, 1, -1 do
			local robo = robos[n]
			if vivas[robo.raiz] then
				continue
			end
			if not robo.someEm then
				robo.someEm = agora + ConfigDefesa.tempoRenascer
				Vida.explodir(robo.personagem)
			elseif agora >= robo.someEm then
				-- A contagem de cima cria outra no lugar.
				table.remove(robos, n)
				robo.personagem:Destroy()
			end
		end
		for _, robo in robos do
			if robo.someEm then
				continue
			end
			local alvo = robo.naveAlvo
			if agora >= robo.pensaEm or (alvo and (not vivas[alvo.raiz] or not Naves.visivel(alvo))) then
				robo.pensaEm = agora + sorte:NextNumber(1.5, 3)
				pensar(robo, Naves.inimigas(robo.equipe))
				alvo = robo.naveAlvo
			end
			local predio = robo.predioAlvo
			local destino = Vector3.new(0, CONFIG.alturaMin, 0)
			if alvo then
				destino = alvo.raiz.Position
			elseif predio then
				destino = predio.Position + Vector3.yAxis * (predio.Size.Y / 2 - 4)
			end
			local pedaco = robo.pedaco
			if pedaco and pedaco.Parent then
				voar(robo, pedaco.Position, true, dt)
			else
				voar(robo, destino, false, dt)
			end
			if (alvo or predio) and Combate.aberto() then
				lutar(robo, destino, soCidade)
			end
		end
	end)
end

-- Começo da rodada: todas nascem de novo.
function Robos.comecar()
	limpar()
	ligado = true
end

-- Sem ninguém jogando, não gasta o computador.
function Robos.parar()
	limpar()
	ligado = false
end

return Robos
