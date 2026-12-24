--!strict
-- Desenha os enfeites da cidade (M07, M12). Só existem na tela: não param tiros nem o OVNI.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Shared = script.Parent.Parent
local Config = require(Shared.Config.Cidade)
local Decoracao = require(Shared.Cidade.Decoracao)
local Layout = require(Shared.Cidade.Layout)
local Pecas = require(script.Parent.Pecas)
local Visual = require(Shared.Config.Visual)

local TAG_ALVO = "AlvoCidade"
-- Quanto tempo de cada quadro a montagem pode usar. Assim o jogo não trava enquanto a cidade aparece.
local SEGUNDOS_POR_QUADRO = 0.004

local pasta = Instance.new("Folder")
pasta.Name = "EnfeitesDaCidade"
pasta.Parent = workspace

local FUMACA = "rbxasset://textures/particles/smoke_main.dds"
local FOGO = "rbxasset://textures/particles/fire_main.dds"

local function sequencia(inicio: number, meio: number, fim: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, inicio),
		NumberSequenceKeypoint.new(0.35, meio),
		NumberSequenceKeypoint.new(1, fim),
	})
end

local function fumaca(porSegundo: number, segundos: number, tamanho: number, sobe: number, cor: Color3): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = FUMACA
	e.Rate = porSegundo
	e.Lifetime = NumberRange.new(segundos * 0.8, segundos)
	e.Speed = NumberRange.new(sobe * 0.8, sobe)
	e.Size = sequencia(tamanho * 0.3, tamanho * 0.7, tamanho)
	e.Transparency = sequencia(0.35, 0.5, 1)
	e.Color = ColorSequence.new(cor)
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-12, 12)
	e.SpreadAngle = Vector2.new(8, 8)
	e.Acceleration = Vector3.new(1.2, 0, 0.6) -- o vento
	e.LightInfluence = 1
	return e
end

local EFEITOS: { [string]: () -> ParticleEmitter } = {
	Fumaca = function()
		return fumaca(2.2, 11, 36, 12, Color3.fromRGB(40, 37, 36))
	end,
	FumacaLonge = function()
		return fumaca(0.8, 20, 120, 13, Color3.fromRGB(52, 48, 46))
	end,
	Vapor = function()
		return fumaca(3, 3, 9, 5, Color3.fromRGB(190, 190, 190))
	end,
	Fogo = function()
		local e = Instance.new("ParticleEmitter")
		e.Texture = FOGO
		e.Rate = 14
		e.Lifetime = NumberRange.new(0.8, 1.5)
		e.Speed = NumberRange.new(6, 11)
		e.Size = sequencia(7, 9, 1)
		e.Transparency = sequencia(0.3, 0.2, 1)
		e.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 80, 20))
		e.Rotation = NumberRange.new(0, 360)
		e.SpreadAngle = Vector2.new(14, 14)
		e.LightEmission = 0.8
		e.Brightness = 2
		return e
	end,
}

local comecouEm = os.clock()

local function escrever(parte: Part, texto: string)
	local tela = Instance.new("SurfaceGui")
	tela.Face = Enum.NormalId.Front
	tela.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	tela.PixelsPerStud = 12
	tela.LightInfluence = 0
	local letras = Instance.new("TextLabel")
	letras.Size = UDim2.fromScale(0.9, 0.8)
	letras.Position = UDim2.fromScale(0.05, 0.1)
	letras.BackgroundTransparency = 1
	letras.Text = texto
	letras.TextScaled = true
	letras.Font = Enum.Font.GothamBlack
	letras.TextColor3 = Color3.fromRGB(16, 16, 20)
	letras.Parent = tela
	tela.Parent = parte
end

local function montar(nome: string, pecas: { Decoracao.Peca }, deUmaVez: boolean?): Model
	local modelo = Instance.new("Model")
	modelo.Name = nome
	for _, peca in pecas do
		local parte = Instance.new("Part")
		parte.Anchored = true
		parte.CanCollide = false
		parte.CanTouch = false
		parte.CanQuery = false
		parte.CastShadow = false
		parte.Material = (Enum.Material :: any)[peca.material]
		parte.Color = Color3.fromRGB(peca.cor[1], peca.cor[2], peca.cor[3])
		parte.Reflectance = peca.reflexo or 0
		local t = peca.tamanho
		local lugar = CFrame.new(peca.centro.x, peca.centro.y, peca.centro.z)
		if peca.giro then
			lugar *= CFrame.fromOrientation(math.rad(peca.giro.x), math.rad(peca.giro.y), math.rad(peca.giro.z))
		end
		if peca.forma == "Cylinder" then
			-- O cilindro do Roblox nasce deitado no eixo X.
			parte.Shape = Enum.PartType.Cylinder
			parte.Size = Vector3.new(t.y, t.x, t.z)
			lugar *= CFrame.Angles(0, 0, math.rad(90))
		else
			if peca.forma == "Ball" then
				parte.Shape = Enum.PartType.Ball
			end
			parte.Size = Vector3.new(t.x, t.y, t.z)
		end
		parte.CFrame = lugar
		if peca.luz then
			local luz = Instance.new("PointLight")
			luz.Range = peca.luz
			luz.Color = parte.Color
			luz.Brightness = 4
			luz.Shadows = false
			luz.Parent = parte
		end
		if peca.efeito then
			parte.Transparency = 1
			EFEITOS[peca.efeito]().Parent = parte
		end
		if peca.texto then
			escrever(parte, peca.texto)
		end
		parte.Parent = modelo
		if not deUmaVez and os.clock() - comecouEm > SEGUNDOS_POR_QUADRO then
			task.wait()
			comecouEm = os.clock()
		end
	end
	return modelo
end

local layout = Layout.gerar(Config)
local enfeites: { [string]: Model } = {}
local escombros: { [string]: Model } = {}
local predios: { [string]: Layout.Predio } = {}
local caindo: { [string]: RBXScriptConnection } = {}

-- Os enfeites afundam junto com a cópia do prédio, que Efeitos/Invasao desenha.
local function desabar(nome: string, enfeite: Model, altura: number)
	local inicio = enfeite:GetPivot()
	local fim = Pecas.fimDaQueda(inicio, altura)
	local segundos = Pecas.segundosDaQueda(altura)
	local passou = 0
	caindo[nome] = RunService.RenderStepped:Connect(function(dt)
		passou += dt
		local t = math.min(passou / segundos, 1)
		if t >= 1 then
			caindo[nome]:Disconnect()
			caindo[nome] = nil
			enfeite.Parent = nil
			enfeite:PivotTo(inicio)
		else
			enfeite:PivotTo(inicio:Lerp(fim, t * t))
		end
	end)
end

-- O servidor tira a etiqueta quando o prédio cai e põe de volta quando ele levanta.
-- Um prédio longe, que o Roblox tirou da memória, também perde a etiqueta aqui, mas com vida.
local function atualizar(alvo: Instance, dePe: boolean)
	local enfeite = enfeites[alvo.Name]
	if not enfeite then
		return
	end
	local caiu = not dePe and alvo:GetAttribute("Vida") == 0
	if caiu and not escombros[alvo.Name] then
		-- Montados só quando o prédio cai: a maioria nunca aparece.
		escombros[alvo.Name] = montar("Escombros", Decoracao.escombros(predios[alvo.Name], Config, Visual), true)
		escombros[alvo.Name].Parent = pasta
	elseif not caiu and escombros[alvo.Name] then
		escombros[alvo.Name]:Destroy()
		escombros[alvo.Name] = nil
	end
	if dePe then
		if caindo[alvo.Name] then
			caindo[alvo.Name]:Disconnect()
			caindo[alvo.Name] = nil
			enfeite:PivotTo((alvo :: BasePart).CFrame)
		end
		enfeite.Parent = pasta
	elseif caiu and enfeite.Parent and not caindo[alvo.Name] then
		desabar(alvo.Name, enfeite, (alvo :: BasePart).Size.Y)
	elseif not caiu then
		enfeite.Parent = nil
	end
end

CollectionService:GetInstanceAddedSignal(TAG_ALVO):Connect(function(alvo)
	atualizar(alvo, true)
end)
CollectionService:GetInstanceRemovedSignal(TAG_ALVO):Connect(function(alvo)
	atualizar(alvo, false)
end)

montar("Arredores", Decoracao.arredores(layout, Config, Visual)).Parent = pasta
montar("Ruas", Decoracao.ruas(layout, Config, Visual)).Parent = pasta
local chamas = Decoracao.emChamas(layout, Config, Visual)
local paineis = Decoracao.paineis(layout, Config, Visual)
for _, predio in layout.predios do
	local nome = Layout.nomeDoPredio(predio.id)
	local pecas = Decoracao.predio(predio, Config, Visual, chamas[predio.id])
	if paineis[predio.id] then
		table.insert(pecas, paineis[predio.id])
	end
	local modelo = montar(nome, pecas)
	modelo.WorldPivot = CFrame.new(predio.centro.x, predio.centro.y, predio.centro.z)
	predios[nome] = predio
	enfeites[nome] = modelo
	for _, alvo in CollectionService:GetTagged(TAG_ALVO) do
		if alvo.Name == nome then
			atualizar(alvo, true)
			break
		end
	end
end
