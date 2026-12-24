--!strict
-- Torres antiaéreas (M05): aparecem com o tempo, miram, atiram e acertam. Tudo no servidor.
-- O cliente recebe avisos pelo RemoteEvent EfeitoDefesa e só desenha (ver Shared/Efeitos).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Invasao.Alvos)
local ConfigCidade = require(ReplicatedStorage.Shared.Config.Cidade)
local ConfigDefesa = require(ReplicatedStorage.Shared.Config.Defesa)
local Equipes = require(script.Parent.Parent.Ovni.Equipes)
local Regras = require(ReplicatedStorage.Shared.Defesa.Regras)
local Vida = require(script.Parent.Parent.Ovni.Vida)

assert(Regras.validar(ConfigDefesa))

type Torre = { alvo: BasePart, boca: Vector3, prontaEm: number }
type Tiro = { id: number, pos: Vector3, direcao: Vector3, resta: number }

local Torres = {}

local torres: { Torre } = {}
local tiros: { [number]: Tiro } = {}
local proximoId = 0
local levantadas = 0
local comecouEm: number? = nil

local function tabela(v: Vector3): Regras.Vetor
	return { x = v.X, y = v.Y, z = v.Z }
end

local function peca(nome: string, tamanho: Vector3, posicao: Vector3, cor: Color3, pai: Instance): Part
	local parte = Instance.new("Part")
	parte.Name = nome
	parte.Anchored = true
	parte.Size = tamanho
	parte.Position = posicao
	parte.Color = cor
	parte.Material = Enum.Material.Metal
	parte.TopSurface = Enum.SurfaceType.Smooth
	parte.BottomSurface = Enum.SurfaceType.Smooth
	parte.Parent = pai
	return parte
end

local function criar(n: number, x: number, z: number, pasta: Instance): Torre
	local altura = ConfigDefesa.alturaTorre
	-- A caixa invisível é o alvo: um pouco maior que a torre, para ser fácil de acertar.
	local alvo =
		peca(`Torre_{n}`, Vector3.new(12, altura + 6, 12), Vector3.new(x, (altura + 6) / 2, z), Color3.new(), pasta)
	alvo.Transparency = 1
	alvo.CanCollide = false
	alvo:SetAttribute("Tipo", "Torre")
	alvo:SetAttribute("Vida", ConfigDefesa.vidaTorre)
	alvo:SetAttribute("VidaMax", ConfigDefesa.vidaTorre)
	alvo:SetAttribute("Pontos", ConfigDefesa.pontosTorre)

	local boca = Vector3.new(x, altura, z)
	local cinza = Color3.fromRGB(90, 95, 105)
	local coluna = peca("Coluna", Vector3.new(5, altura, 5), Vector3.new(x, altura / 2, z), cinza, alvo)
	coluna.CanQuery = false
	local base = peca("Base", Vector3.new(9, 2, 9), Vector3.new(x, altura - 5, z), cinza, alvo)
	base.CanQuery = false
	local olho = peca("Olho", Vector3.new(9, 9, 9), boca, Color3.fromRGB(200, 60, 20), alvo)
	olho.Shape = Enum.PartType.Ball
	olho.Material = Enum.Material.Neon
	olho.CanQuery = false
	return { alvo = alvo, boca = boca, prontaEm = 0 }
end

function Torres.iniciar(cidade: Instance, estado: Instance)
	local efeito = Instance.new("RemoteEvent")
	efeito.Name = "EfeitoDefesa"
	efeito.Parent = ReplicatedStorage

	local pasta = Instance.new("Folder")
	pasta.Name = "Torres"
	pasta.Parent = cidade
	for n, posicao in Regras.posicoes(ConfigDefesa, ConfigCidade) do
		local torre = criar(n, posicao.x, posicao.z, pasta)
		Alvos.esconder(torre.alvo)
		table.insert(torres, torre)
	end

	local soCidade = RaycastParams.new()
	soCidade.FilterType = Enum.RaycastFilterType.Include
	soCidade.FilterDescendantsInstances = { cidade }

	-- As torres defendem a cidade: quem é da União da Terra elas não veem nem acertam (M20).
	local function raizDoAlvo(jogador: Player): BasePart?
		local personagem = jogador.Character
		if not personagem or Vida.destruido(jogador) or not Equipes.atacaCidade(jogador) then
			return nil
		end
		return personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	end

	-- O OVNI mais perto que a torre consegue ver. Invisível ou protegido, ela não vê.
	local function escolher(torre: Torre): BasePart?
		local melhor, menor = nil, ConfigDefesa.alcance
		for _, jogador in Players:GetPlayers() do
			local raiz = raizDoAlvo(jogador)
			if
				not raiz
				or ((raiz:GetAttribute("PoderAte") or 0) :: number) > time()
				or (raiz.Parent :: Instance):FindFirstChildOfClass("ForceField")
			then
				continue
			end
			local ate = raiz.Position - torre.boca
			if ate.Magnitude <= menor and not workspace:Raycast(torre.boca, ate, soCidade) then
				melhor, menor = raiz, ate.Magnitude
			end
		end
		return melhor
	end

	local function atirar(torre: Torre, raiz: BasePart)
		local d = Regras.mirar(
			tabela(torre.boca),
			tabela(raiz.Position),
			tabela(raiz.AssemblyLinearVelocity),
			ConfigDefesa.velocidadeTiro
		)
		proximoId += 1
		local direcao = Vector3.new(d.x, d.y, d.z)
		-- O tiro vai um pouco além do alcance, para não sumir na cara de quem está fugindo.
		tiros[proximoId] = { id = proximoId, pos = torre.boca, direcao = direcao, resta = ConfigDefesa.alcance * 1.5 }
		efeito:FireAllClients("Disparo", proximoId, torre.boca, direcao)
	end

	local function acabar(tiro: Tiro, ponto: Vector3)
		tiros[tiro.id] = nil
		efeito:FireAllClients("Fim", tiro.id, ponto)
	end

	local function mover(tiro: Tiro, dt: number)
		local passo = tiro.direcao * ConfigDefesa.velocidadeTiro * dt
		local antes, depois = tiro.pos, tiro.pos + passo
		local parede = workspace:Raycast(antes, passo, soCidade)
		local fim = if parede then parede.Position else depois
		for _, jogador in Players:GetPlayers() do
			local raiz = raizDoAlvo(jogador)
			if raiz and Regras.acertou(tabela(antes), tabela(fim), tabela(raiz.Position), ConfigDefesa.raioAcerto) then
				Vida.danificar(jogador, ConfigDefesa.dano)
				acabar(tiro, fim)
				return
			end
		end
		tiro.pos = depois
		tiro.resta -= passo.Magnitude
		if parede or tiro.resta <= 0 then
			acabar(tiro, fim)
		end
	end

	RunService.PostSimulation:Connect(function(dt)
		if not comecouEm then
			return
		end
		local agora = workspace:GetServerTimeNow()
		local numero = Regras.nivel(ConfigDefesa, agora - comecouEm)
		local nivel = ConfigDefesa.niveis[numero]
		estado:SetAttribute("Nivel", numero)
		while levantadas < nivel.torres do
			levantadas += 1
			local torre = torres[levantadas]
			Alvos.levantar(torre.alvo)
			-- Cada torre começa num momento diferente, para não atirarem todas juntas.
			torre.prontaEm = agora + nivel.intervalo * (1 + levantadas % 4 / 4)
		end

		for _, tiro in table.clone(tiros) do
			mover(tiro, dt)
		end
		for n = 1, levantadas do
			local torre = torres[n]
			if agora >= torre.prontaEm and Alvos.dePe(torre.alvo) then
				local raiz = escolher(torre)
				if raiz then
					atirar(torre, raiz)
					torre.prontaEm = agora + nivel.intervalo
				end
			end
		end
	end)
end

function Torres.comecar(agora: number)
	for _, torre in torres do
		Alvos.esconder(torre.alvo)
	end
	levantadas = 0
	comecouEm = agora
end

-- Fim da rodada: param de atirar, e os tiros que estavam no ar não valem mais.
function Torres.parar()
	comecouEm = nil
	table.clear(tiros)
end

return Torres
