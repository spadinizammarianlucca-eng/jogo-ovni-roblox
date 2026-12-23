--!strict
-- Desenha os poderes (M03): laser, bomba, explosões e OVNI invisível. Não muda nada no jogo de verdade.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = script.Parent.Parent
local Classes = require(Shared.Config.Classes)
local Regras = require(Shared.Classes.Regras)
local Trajetoria = require(Shared.Poderes.Trajetoria)

local efeito = ReplicatedStorage:WaitForChild("EfeitoPoder") :: RemoteEvent

local pasta = Instance.new("Folder")
pasta.Name = "EfeitosLocais"
pasta.Parent = workspace

local desenhos: { [number]: any } = {}

local function tabela(v: Vector3): Trajetoria.Vetor
	return { x = v.X, y = v.Y, z = v.Z }
end

local function vetor(v: Trajetoria.Vetor): Vector3
	return Vector3.new(v.x, v.y, v.z)
end

local function brilho(forma: Enum.PartType, tamanho: Vector3, cor: Color3): Part
	local parte = Instance.new("Part")
	parte.Shape = forma
	parte.Size = tamanho
	parte.Color = cor
	parte.Material = Enum.Material.Neon
	parte.Anchored = true
	parte.CanCollide = false
	parte.CanTouch = false
	parte.CanQuery = false
	parte.CastShadow = false
	parte.Parent = pasta
	return parte
end

local function aoDisparar(dados: any)
	local classe = Regras.porId(Classes, dados.classe)
	if not classe then
		return
	end
	local poder = classe.poder
	local cor = Color3.fromRGB(table.unpack(classe.cor))
	local parte = if poder.tipo == "Laser"
		then brilho(Enum.PartType.Block, Vector3.new(1.2, 1.2, 16), cor)
		else brilho(Enum.PartType.Ball, Vector3.new(6, 6, 6), cor)
	parte.Position = dados.pos
	desenhos[dados.id] = {
		parte = parte,
		poder = poder,
		cor = cor,
		pos = tabela(dados.pos),
		movimento = tabela(dados.movimento),
		alvo = dados.alvo and tabela(dados.alvo),
		idade = 0,
	}
end

local function aoAcertar(dados: any)
	local desenho = desenhos[dados.id]
	local cor = if desenho then desenho.cor else Color3.new(1, 1, 1)
	if desenho then
		desenho.parte:Destroy()
		desenhos[dados.id] = nil
	end

	local duracao = if dados.tipo == "Bomba" then 0.7 else 0.35
	local diametro = if dados.tipo == "Bomba" then dados.raio * 2 else 14
	local bola = brilho(Enum.PartType.Ball, Vector3.one, cor)
	bola.Position = dados.ponto
	TweenService:Create(bola, TweenInfo.new(duracao), { Size = Vector3.one * diametro, Transparency = 1 }):Play()
	Debris:AddItem(bola, duracao)

	-- Prédios acertados piscam. Com streaming, um prédio longe pode não existir neste cliente.
	for _, alvo in dados.alvos do
		if typeof(alvo) == "Instance" then
			local pisca = Instance.new("Highlight")
			pisca.FillColor = cor
			pisca.OutlineColor = cor
			pisca.FillTransparency = 0.3
			pisca.DepthMode = Enum.HighlightDepthMode.Occluded
			pisca.Adornee = alvo
			pisca.Parent = pasta
			TweenService:Create(pisca, TweenInfo.new(0.8), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
			Debris:AddItem(pisca, 0.8)
		end
	end
end

efeito.OnClientEvent:Connect(function(evento, dados)
	if evento == "Disparo" then
		aoDisparar(dados)
	elseif evento == "Impacto" then
		aoAcertar(dados)
	end
end)

-- Partes de cada OVNI e a transparência normal delas.
local normais: { [Model]: { [BasePart]: number } } = setmetatable({}, { __mode = "k" }) :: any

local function mostrarOvni(personagem: Model, invisivel: boolean, meu: boolean)
	local guardadas = normais[personagem]
	if invisivel and not guardadas then
		guardadas = {}
		for _, parte in personagem:GetChildren() do
			if parte:IsA("BasePart") and parte.Transparency < 1 then
				guardadas[parte] = parte.Transparency
				-- O dono ainda enxerga um fantasma do próprio OVNI, para conseguir voar.
				parte.Transparency = if meu then 0.8 else 1
			end
		end
		normais[personagem] = guardadas
	elseif not invisivel and guardadas then
		for parte, normal in guardadas do
			parte.Transparency = normal
		end
		normais[personagem] = nil
	end
end

RunService.RenderStepped:Connect(function(dt)
	for id, desenho in desenhos do
		local poder = desenho.poder
		if poder.tipo == "Laser" then
			desenho.pos, desenho.movimento =
				Trajetoria.passoLaser(desenho.pos, desenho.movimento, desenho.alvo, poder.velocidade, desenho.idade, dt)
		else
			desenho.pos, desenho.movimento = Trajetoria.passoBomba(desenho.pos, desenho.movimento, poder.gravidade, dt)
		end
		desenho.idade += dt
		local pos = vetor(desenho.pos)
		local direcao = vetor(desenho.movimento)
		desenho.parte.CFrame = if direcao.Magnitude > 1e-3 then CFrame.lookAlong(pos, direcao) else CFrame.new(pos)
		-- Se o aviso de impacto se perder, não deixa o desenho para sempre.
		if desenho.idade > poder.tempoMax + 1 then
			desenho.parte:Destroy()
			desenhos[id] = nil
		end
	end

	local agora = time()
	for _, jogador in Players:GetPlayers() do
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		if personagem and raiz then
			local ate = (raiz:GetAttribute("PoderAte") or 0) :: number
			mostrarOvni(personagem, agora < ate, jogador == Players.LocalPlayer)
		end
	end
end)
