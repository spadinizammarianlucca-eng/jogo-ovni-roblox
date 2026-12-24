--!strict
-- Luz, propulsor, fumaça e faíscas dos OVNIs (M13). Só enfeite, no computador de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = script.Parent.Parent
local Classes = require(Shared.Config.Classes)
local Config = require(Shared.Config.Visual).ovni
local Equipes = require(Shared.Config.Equipes)
local Naves = require(script.Parent.Naves)
local Pecas = require(script.Parent.Pecas)
local Regras = require(Shared.Classes.Regras)
local RegrasDefesa = require(Shared.Defesa.Regras)

local FUMACA = "rbxasset://textures/particles/smoke_main.dds"
local FAISCA = "rbxasset://textures/particles/sparkles_main.dds"

-- Partículas por segundo.
local PROPULSOR = 24

local rodada = ReplicatedStorage:WaitForChild("Rodada")

type Enfeite = {
	parte: Part,
	classe: string,
	luz: PointLight,
	propulsor: ParticleEmitter,
	fumaca: ParticleEmitter,
	faiscas: ParticleEmitter,
}

local enfeites: { [BasePart]: Enfeite } = {}

local function encolher(tamanho: number, fim: number): NumberSequence
	return NumberSequence.new(tamanho, fim)
end

local function criar(classe: any): Enfeite
	local cor = Color3.fromRGB(table.unpack(classe.cor))
	-- Uma parte invisível que segue o OVNI: assim nada entra no personagem, que é do servidor.
	local parte = Instance.new("Part")
	parte.Name = "EnfeiteOvni"
	parte.Size = Vector3.new(4, 2, 4)
	parte.Transparency = 1

	-- Embaixo do OVNI: no meio dele, a luz pintava o metal todo da cor da classe.
	local embaixo = Instance.new("Attachment")
	embaixo.Position = Vector3.new(0, -7, 0)
	embaixo.Parent = parte
	local luz = Instance.new("PointLight")
	luz.Color = cor
	luz.Range = Config.luzAlcance
	luz.Brightness = Config.luzForca
	luz.Parent = embaixo

	local propulsor = Instance.new("ParticleEmitter")
	propulsor.Name = "Propulsor"
	propulsor.Texture = FUMACA
	propulsor.EmissionDirection = Enum.NormalId.Bottom
	propulsor.Rate = PROPULSOR
	propulsor.Lifetime = NumberRange.new(0.25, 0.45)
	propulsor.Speed = NumberRange.new(14, 20)
	propulsor.Size = encolher(2.6, 0.4)
	propulsor.Transparency = encolher(0.7, 1)
	propulsor.Color = ColorSequence.new(cor)
	propulsor.LightEmission = 1
	propulsor.Rotation = NumberRange.new(0, 360)
	propulsor.Parent = parte

	local fumaca = Instance.new("ParticleEmitter")
	fumaca.Name = "Fumaca"
	fumaca.Texture = FUMACA
	fumaca.Rate = 0
	fumaca.Lifetime = NumberRange.new(1.2, 2)
	fumaca.Speed = NumberRange.new(4, 8)
	fumaca.Size = encolher(4, 13)
	fumaca.Transparency = encolher(0.15, 1)
	fumaca.Color = ColorSequence.new(Color3.fromRGB(38, 35, 34))
	fumaca.LightInfluence = 1
	fumaca.Rotation = NumberRange.new(0, 360)
	fumaca.RotSpeed = NumberRange.new(-30, 30)
	fumaca.SpreadAngle = Vector2.new(20, 20)
	fumaca.Parent = parte

	local faiscas = Instance.new("ParticleEmitter")
	faiscas.Name = "Faiscas"
	faiscas.Texture = FAISCA
	faiscas.Rate = 0
	faiscas.Lifetime = NumberRange.new(0.3, 0.7)
	faiscas.Speed = NumberRange.new(14, 28)
	faiscas.Size = encolher(0.7, 0.1)
	faiscas.Color = ColorSequence.new(Color3.fromRGB(255, 220, 140), Color3.fromRGB(255, 110, 30))
	faiscas.LightEmission = 1
	faiscas.Brightness = 3
	faiscas.Acceleration = Vector3.new(0, -50, 0)
	faiscas.SpreadAngle = Vector2.new(180, 180)
	faiscas.Parent = parte

	Pecas.soVisual(parte)
	return {
		parte = parte,
		classe = classe.id,
		luz = luz,
		propulsor = propulsor,
		fumaca = fumaca,
		faiscas = faiscas,
	}
end

local function apagar(raiz: BasePart)
	local enfeite = enfeites[raiz]
	if enfeite then
		enfeite.parte:Destroy()
		enfeites[raiz] = nil
	end
end

RunService.RenderStepped:Connect(function()
	local agora = time()
	local tecnologia = (rodada:GetAttribute("Tecnologia") or 0) :: number
	local vistas: { [BasePart]: boolean } = {}
	for _, nave in Naves.todas() do
		local raiz, humanoide = nave.raiz, nave.humanoide
		-- Quando a nave explode, o servidor tira a classe dela.
		local classe = Regras.porId(Classes, raiz:GetAttribute("Classe"))
		-- As navezinhas do cargueiro (M23) são muitas e pequenas: ficam sem enfeite, para não pesar.
		if not classe or raiz:GetAttribute("Forca") then
			continue
		end
		vistas[raiz] = true
		local enfeite = enfeites[raiz]
		if not enfeite or enfeite.classe ~= classe.id then
			apagar(raiz)
			enfeite = criar(classe)
			enfeites[raiz] = enfeite
		end
		enfeite.parte.CFrame = raiz.CFrame

		-- Invisível não pode ser entregue pela luz nem pela fumaça.
		local aparece = agora >= ((raiz:GetAttribute("PoderAte") or 0) :: number)
		local estrago = RegrasDefesa.estrago(humanoide.Health, humanoide.MaxHealth, Config.danoAparece)
		-- Só a nave deste jogador ilumina em volta: uma luz em cada nave deixava o jogo lento (M21).
		enfeite.luz.Enabled = aparece and nave.jogador == Players.LocalPlayer
		-- Muito estragado, a luz falha.
		enfeite.luz.Brightness = Config.luzForca * (1 - estrago * 0.6 * math.abs(math.sin(agora * 17)))
		enfeite.propulsor.Enabled = aparece
		-- A tecnologia capturada deixa o propulsor da Terra mais forte (M22).
		local captura = Regras.equipeDe(Equipes, classe).capturaPedacos
		enfeite.propulsor.Rate = PROPULSOR * (1 + if captura then tecnologia else 0)
		enfeite.fumaca.Enabled = aparece and estrago > 0
		enfeite.fumaca.Rate = 4 + 10 * estrago
		enfeite.faiscas.Enabled = aparece and estrago > 0
		enfeite.faiscas.Rate = 6 + 20 * estrago
	end
	for raiz in enfeites do
		if not vistas[raiz] then
			apagar(raiz)
		end
	end
end)
