--!strict
-- Desenha a batalha das naves-mãe (M24): warp, tiros, escudo, laser gigante, queda e destroço.
-- Não muda nada no jogo de verdade. Tudo sai dos atributos da pasta Rodada (ver server/Batalha/NavesMae),
-- então quem entra no meio também vê.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = script.Parent.Parent
local Classes = require(Shared.Classes.Regras)
local Config = require(Shared.Config.NavesMae)
local Equipes = require(Shared.Config.Equipes)
local Estilo = require(Shared.Interface.Estilo)
local Gigante = require(script.Parent.Gigante)
local Pecas = require(script.Parent.Pecas)
local Regras = require(Shared.Batalha.NavesMae)

local FOGO = Color3.fromRGB(255, 150, 40)
local CLARO = Color3.fromRGB(255, 240, 215)
local QUEIMADO = Color3.fromRGB(92, 84, 78)
local VERMELHO = Color3.fromRGB(255, 80, 70)
local VERDE = Color3.fromRGB(90, 230, 120)
local ESCONDIDO = CFrame.new(0, -5000, 0)
local TAMANHO_ESCUDO = 270

type Nave = { pecas: { Gigante.Peca }, esticada: number, queimada: boolean, parou: boolean, partiu: boolean }

local eu = Players.LocalPlayer
local rodada = ReplicatedStorage:WaitForChild("Rodada")
local efeito = ReplicatedStorage:WaitForChild("EfeitoMae") :: UnreliableRemoteEvent
local sorte = Random.new()

local naves: { [string]: Nave } = {}
-- Escudo e laser: criados quando a batalha começa.
local escudo: Part? = nil
local laser: { fora: Part, dentro: Part, carga: Part, bate: Part }? = nil
local ultimaFase = ""
local quebrou = false
local explodeEm = 0

local placa = Gigante.placa("MarcaNaveMae", VERMELHO)

-- A vida da nave que precisa ser destruída antes do laser.
local caixa = Instance.new("Frame")
caixa.Name = "VidaMae"
caixa.AnchorPoint = Vector2.new(0.5, 0)
caixa.Position = UDim2.new(0.5, 0, 0, 222)
caixa.Size = UDim2.fromOffset(360, 24)
caixa.BackgroundColor3 = Estilo.FUNDO
caixa.BackgroundTransparency = 0.25
caixa.Visible = false
Estilo.arredondar(caixa, 8)
local cheio = Instance.new("Frame")
cheio.Name = "Cheio"
cheio.BorderSizePixel = 0
cheio.BackgroundTransparency = 0.2
Estilo.arredondar(cheio, 8)
cheio.Parent = caixa
local rotulo = Estilo.texto("Texto", "", 16)
rotulo.Size = UDim2.fromScale(1, 1)
rotulo.Parent = caixa
caixa.Parent = placa.tela

local function corDa(id: string): Color3
	return Color3.fromRGB(table.unpack(Classes.porId(Equipes, id).cor))
end

local function apagarNave(lado: string)
	local nave = naves[lado]
	if nave then
		for _, peca in nave.pecas do
			peca.parte:Destroy()
		end
		naves[lado] = nil
	end
end

local function limpar()
	apagarNave("Defesa")
	apagarNave("Ataque")
	if escudo then
		escudo:Destroy()
		escudo = nil
	end
	if laser then
		for _, parte in laser :: any do
			parte:Destroy()
		end
		laser = nil
	end
	quebrou = false
	placa.esconder()
	caixa.Visible = false
end

local function particulas(
	textura: string,
	quantas: number,
	segundos: number,
	sobe: number,
	tamanho: number
): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = textura
	e.Rate = quantas
	e.Lifetime = NumberRange.new(segundos * 0.8, segundos)
	e.Speed = NumberRange.new(sobe * 0.8, sobe)
	e.Size = NumberSequence.new(tamanho * 0.5, tamanho)
	e.Transparency = NumberSequence.new(0.3, 1)
	e.Rotation = NumberRange.new(0, 360)
	e.SpreadAngle = Vector2.new(12, 12)
	return e
end

-- Apaga as luzes, escurece o casco e põe fogo e fumaça em alguns pontos.
local function queimar(nave: Nave)
	nave.queimada = true
	for _, peca in nave.pecas do
		peca.parte.Color = QUEIMADO
		peca.parte.Material = Enum.Material.Metal
	end
	local base = nave.pecas[1]
	for n = 1, 3 do
		local ponto = Instance.new("Attachment")
		local angulo = n / 3 * 2 * math.pi + 0.6
		ponto.Position = Vector3.new(math.cos(angulo) * 0.28, 0.1, math.sin(angulo) * 0.28) * base.tamanho
		ponto.Parent = base.parte
		-- A fumaça sobe reta mesmo com a nave torta.
		local fumaca = particulas("rbxasset://textures/particles/smoke_main.dds", 1.2, 8, 14, 60)
		fumaca.Color = ColorSequence.new(Color3.fromRGB(40, 37, 36))
		fumaca.LightInfluence = 1
		fumaca.Parent = ponto
		local fogo = particulas("rbxasset://textures/particles/fire_main.dds", 8, 1.6, 12, 26)
		fogo.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 80, 20))
		fogo.LightEmission = 0.8
		fogo.Brightness = 2
		fogo.Parent = ponto
	end
end

local function perto(centro: Vector3, raio: number): Vector3
	return centro + sorte:NextUnitVector() * sorte:NextNumber(raio * 0.4, raio)
end

-- Põe uma das naves no lugar certo. Devolve o centro dela, ou nil se ela não está aqui.
local function desenharNave(lado: string, id: string, fase: string, t: number, salva: boolean): CFrame?
	local modo, valor, estica = Regras.nave(Config, lado == "Defesa", fase, t, salva)
	if modo == "Fora" then
		apagarNave(lado)
		return nil
	end
	local dados = Config.naves[id]
	local nave = naves[lado]
	if not nave then
		local pecas = Gigante.montar(dados.modelo, dados.escala)
		if not pecas then
			return nil
		end
		nave = { pecas = pecas, esticada = 1, queimada = false, parou = false, partiu = false }
		naves[lado] = nave
	end
	local lugar = rodada:GetAttribute(`MaeLugar{lado}`) :: CFrame
	local centro: CFrame
	if modo == "Caindo" then
		if not nave.queimada then
			queimar(nave)
		end
		-- Cai de bico e torta, e fica assim no chão.
		local altura = Config.altura + (dados.repouso - Config.altura) * valor
		centro = CFrame.new(lugar.X, altura, lugar.Z)
			* lugar.Rotation
			* CFrame.Angles(math.rad(-14) * valor, 0, math.rad(17) * valor)
	else
		local balanco = if estica == 1 and valor == 0 then math.sin(workspace:GetServerTimeNow() * 0.9) * 2 else 0
		centro = lugar * CFrame.new(0, balanco, -valor)
		-- Um clarão quando freia e outro quando dispara.
		local cor = corDa(id)
		if (fase == "Chegando" or fase == "Rival") and estica <= 1.01 and not nave.parou then
			nave.parou = true
			Pecas.explosao(lugar.Position, 380, 0.6, cor)
		elseif fase == "Queda" and estica > 1.01 and not nave.partiu then
			nave.partiu = true
			Pecas.explosao(lugar.Position, 380, 0.7, cor)
		end
	end
	local mudou = math.abs(estica - nave.esticada) > 1e-3
	nave.esticada = estica
	local esticar = Vector3.new(1, 1, estica)
	for _, peca in nave.pecas do
		if mudou then
			peca.parte.Size = peca.tamanho * esticar
		end
		peca.parte.CFrame = centro * (peca.lugar.Rotation + peca.lugar.Position * esticar)
	end
	return centro
end

local function desenharEscudo(forca: number, centro: CFrame?, id: string, fase: string)
	if forca <= 0 or not centro then
		if escudo then
			escudo:Destroy()
			escudo = nil
			-- Quebrou: um clarão e cacos de luz para todo lado.
			if fase == "Laser" and centro and not quebrou then
				quebrou = true
				local cor = corDa(id)
				Pecas.explosao(centro.Position, 420, 0.8, cor)
				for _ = 1, 26 do
					local rumo = sorte:NextUnitVector()
					local caco =
						Pecas.brilho(Enum.PartType.Block, Vector3.new(16, 1, 12) * sorte:NextNumber(0.5, 1.2), cor)
					caco.CFrame = CFrame.lookAlong(centro.Position + rumo * TAMANHO_ESCUDO / 2, rumo)
					TweenService:Create(caco, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						CFrame = CFrame.new(centro.Position + rumo * 330 - Vector3.yAxis * 60)
							* CFrame.Angles(sorte:NextNumber(0, 6), sorte:NextNumber(0, 6), 0),
						Transparency = 1,
					}):Play()
					Debris:AddItem(caco, 1.4)
				end
			end
		end
		return
	end
	local bolha = escudo
	if not bolha then
		bolha = Pecas.brilho(Enum.PartType.Ball, Vector3.one, corDa(id))
		bolha.Material = Enum.Material.ForceField
		escudo = bolha
	end
	-- Enquanto segura o laser, o escudo treme e clareia.
	local sofre = fase == "Laser"
	local treme = if sofre then 1 + 0.02 * math.sin(os.clock() * 60) else 1
	bolha.Color = corDa(id):Lerp(CLARO, if sofre then 0.35 + 0.35 * math.sin(os.clock() * 30) else 0)
	bolha.Transparency = 0.9 - 0.9 * forca
	bolha.Size = Vector3.one * TAMANHO_ESCUDO * (0.3 + 0.7 * forca) * treme
	bolha.CFrame = CFrame.new(centro.Position)
end

local function desenharLaser(fase: string, t: number, de: CFrame?, ate: CFrame?, id: string, comEscudo: boolean)
	local carga = 0
	if fase == "Evacuando" then
		carga = 0.75 * t / Regras.segundosDa(Config, fase)
	elseif fase == "Laser" then
		carga = 1
	end
	if carga <= 0 or not de or not ate then
		if laser then
			for _, parte in laser :: any do
				parte.CFrame = ESCONDIDO
			end
		end
		return
	end
	local cor = corDa(id)
	local raios = laser
	if not raios then
		raios = {
			fora = Pecas.brilho(Enum.PartType.Cylinder, Vector3.one, cor),
			dentro = Pecas.brilho(Enum.PartType.Cylinder, Vector3.one, CLARO),
			carga = Pecas.brilho(Enum.PartType.Ball, Vector3.one, CLARO),
			bate = Pecas.brilho(Enum.PartType.Ball, Vector3.one, CLARO),
		}
		raios.fora.Transparency = 0.35
		laser = raios
	end
	local agora = os.clock()
	local dados = Config.naves[id]
	local boca = de * (Vector3.new(table.unpack(dados.boca)) * dados.escala)
	raios.carga.Size = Vector3.one * (6 + 40 * carga + 3 * math.sin(agora * 40))
	raios.carga.CFrame = CFrame.new(boca)
	if fase ~= "Laser" or t < Config.carregarLaser then
		raios.fora.CFrame, raios.dentro.CFrame, raios.bate.CFrame = ESCONDIDO, ESCONDIDO, ESCONDIDO
		return
	end
	-- Com o escudo ligado, o laser para nele.
	local caminho = ate.Position - boca
	if comEscudo then
		caminho -= caminho.Unit * TAMANHO_ESCUDO / 2
	end
	-- Abre depressa, treme e mostra um miolo branco.
	local grosso = 34 * math.min(1, (t - Config.carregarLaser) / 0.25) * (1 + 0.12 * math.sin(agora * 55))
	local meio = CFrame.lookAlong(boca + caminho / 2, caminho) * CFrame.Angles(0, math.pi / 2, 0)
	raios.fora.Size = Vector3.new(caminho.Magnitude, grosso, grosso)
	raios.dentro.Size = Vector3.new(caminho.Magnitude, grosso * 0.5, grosso * 0.5)
	raios.fora.CFrame, raios.dentro.CFrame = meio, meio
	raios.bate.Size = Vector3.one * grosso * 2
	raios.bate.CFrame = CFrame.new(boca + caminho)
end

-- Explosões pequenas enquanto a nave apanha ou cai, e as grandes no fim e quando ela bate no chão.
local function explodir(fase: string, t: number, vitima: CFrame?, comEscudo: boolean)
	if not vitima then
		return
	end
	if ultimaFase ~= fase and fase == "Queda" then
		Pecas.explosao(vitima.Position, 460, 1.1, FOGO)
		Pecas.explosao(vitima.Position, 280, 0.8, CLARO)
	end
	local apanha = fase == "Laser" and t > Config.carregarLaser and not comEscudo
	if apanha or (fase == "Queda" and t < Config.segundosCaindo) then
		if os.clock() >= explodeEm then
			explodeEm = os.clock() + 0.16
			Pecas.explosao(
				perto(vitima.Position, 75),
				sorte:NextNumber(40, 90),
				0.7,
				if sorte:NextNumber() < 0.5 then FOGO else CLARO
			)
		end
	end
end

local bateu = false
local function baterNoChao(fase: string, t: number, vitima: CFrame?)
	if fase ~= "Queda" then
		bateu = false
	elseif vitima and not bateu and t >= Config.segundosCaindo then
		bateu = true
		local chao = Vector3.new(vitima.X, 10, vitima.Z)
		Pecas.explosao(chao, 380, 1.2, FOGO)
		for n = 1, 10 do
			local angulo = n / 10 * 2 * math.pi
			local rumo = Vector3.new(math.cos(angulo), 0.15, math.sin(angulo))
			local poeira = Pecas.brilho(Enum.PartType.Ball, Vector3.one * 30, Color3.fromRGB(150, 145, 135))
			poeira.Material = Enum.Material.SmoothPlastic
			poeira.Transparency = 0.3
			poeira.Position = chao + rumo * 40
			TweenService:Create(poeira, TweenInfo.new(2.2), {
				Size = Vector3.one * 100,
				Position = chao + rumo * 150,
				Transparency = 1,
			}):Play()
			Debris:AddItem(poeira, 2.2)
		end
	end
end

local function mostrarTela(fase: string, defesa: CFrame?, ataque: CFrame?, idDefesa: string, idAtaque: string)
	local minha = eu.Team and eu.Team:GetAttribute("Id")
	local defendo = minha == idDefesa
	local vista, id = defesa, idDefesa
	if fase == "Rival" or fase == "Evacuando" or fase == "Laser" then
		vista, id = ataque, idAtaque
	end
	if vista and minha and fase ~= "Queda" and fase ~= "Destroco" then
		local nossa = id == minha
		local topo = vista.Position + Vector3.yAxis * 100
		placa.mostrar(if nossa then "NOSSA NAVE-MÃE" else "NAVE-MÃE INIMIGA", topo, corDa(id))
	else
		placa.esconder()
	end
	caixa.Visible = fase == "Evacuando"
	if caixa.Visible then
		local vida = math.clamp((rodada:GetAttribute("MaeVida") or 1) :: number, 0, 1)
		cheio.Size = UDim2.fromScale(vida, 1)
		cheio.BackgroundColor3 = if defendo then VERMELHO else VERDE
		rotulo.Text = if defendo then "Destrua a nave-mãe inimiga!" else "Vida da nossa nave-mãe"
	end
end

RunService.RenderStepped:Connect(function()
	local fase = (rodada:GetAttribute("MaeFase") or "") :: string
	if fase == "" then
		if ultimaFase ~= "" then
			ultimaFase = ""
			limpar()
		end
		return
	end
	local idDefesa = rodada:GetAttribute("MaeDefesa") :: string
	local idAtaque = if Equipes[1].id == idDefesa then Equipes[2].id else Equipes[1].id
	local salva = rodada:GetAttribute("MaeSalva") == true
	local t = workspace:GetServerTimeNow() - ((rodada:GetAttribute("MaeDesde") or 0) :: number)

	local defesa = desenharNave("Defesa", idDefesa, fase, t, salva)
	local ataque = desenharNave("Ataque", idAtaque, fase, t, salva)
	local forca = Regras.escudo(Config, fase, t)
	desenharEscudo(forca, defesa, idDefesa, fase)
	desenharLaser(fase, t, ataque, defesa, idAtaque, forca > 0)
	local vitima = if salva then ataque else defesa
	explodir(fase, t, vitima, forca > 0)
	baterNoChao(fase, t, vitima)
	mostrarTela(fase, defesa, ataque, idDefesa, idAtaque)
	ultimaFase = fase
end)

-- Os tiros das torres da nave da defesa.
efeito.OnClientEvent:Connect(function(boca: Vector3, fim: Vector3, id: string)
	local caminho = fim - boca
	if caminho.Magnitude < 1 then
		return
	end
	local cor = corDa(id)
	local risco = Pecas.brilho(Enum.PartType.Block, Vector3.new(2.4, 2.4, caminho.Magnitude), cor)
	risco.CFrame = CFrame.lookAlong(boca + caminho / 2, caminho)
	TweenService:Create(risco, TweenInfo.new(0.3), { Transparency = 1 }):Play()
	Debris:AddItem(risco, 0.3)
	Pecas.explosao(boca, 16, 0.2, CLARO)
	Pecas.explosao(fim, 14, 0.3, cor)
end)
