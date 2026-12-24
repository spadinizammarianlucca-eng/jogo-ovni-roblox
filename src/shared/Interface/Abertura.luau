--!strict
-- Abertura do cenário (M14): mostra a cidade, o nome dela e a missão antes da escolha do OVNI.

local TweenService = game:GetService("TweenService")

local Cenario = require(script.Parent.Parent.Config.Cenario)
local Estilo = require(script.Parent.Estilo)
local Invasao = require(script.Parent.Parent.Config.Invasao)

local Abertura = {}

local function contornar(rotulo: TextLabel)
	local borda = Instance.new("UIStroke")
	borda.Thickness = 2
	borda.Transparency = 0.4
	borda.Parent = rotulo
	return borda
end

-- O nome encolhe em telas pequenas.
local function limitar(rotulo: TextLabel, maximo: number)
	rotulo.TextScaled = true
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = maximo
	limite.Parent = rotulo
end

function Abertura.camera(segundos: number): CFrame
	local angulo = math.rad(Cenario.inicio + Cenario.giro * segundos)
	return CFrame.lookAt(
		Vector3.new(math.cos(angulo) * Cenario.raio, Cenario.altura, math.sin(angulo) * Cenario.raio),
		Vector3.new(0, Cenario.olharPara, 0)
	)
end

function Abertura.mostrar(interface: Instance, aoComecar: () -> ())
	local tela = Instance.new("ScreenGui")
	tela.Name = "Abertura"
	tela.ResetOnSpawn = false
	tela.IgnoreGuiInset = true
	tela.DisplayOrder = 11

	-- Só embaixo fica escuro, para a cidade aparecer.
	local sombra = Instance.new("Frame")
	sombra.Name = "Sombra"
	sombra.Active = true
	sombra.Size = UDim2.fromScale(1, 1)
	sombra.BackgroundColor3 = Color3.new()
	sombra.BorderSizePixel = 0
	local degrade = Instance.new("UIGradient")
	degrade.Rotation = 90
	degrade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(1, 0.15),
	})
	degrade.Parent = sombra
	sombra.Parent = tela

	local function linha(nome: string, texto: string, tamanho: number, y: number, altura: number): TextLabel
		local rotulo = Estilo.texto(nome, texto, tamanho)
		rotulo.AnchorPoint = Vector2.new(0.5, 1)
		rotulo.Position = UDim2.new(0.5, 0, 1, -y)
		rotulo.Size = UDim2.new(1, -40, 0, altura)
		limitar(rotulo, tamanho)
		contornar(rotulo)
		rotulo.Parent = sombra
		return rotulo
	end
	linha("Nome", string.upper(Cenario.nome), 84, 216, 90)
	linha("Chamada", Cenario.chamada, 26, 182, 32).TextColor3 = Estilo.DESTAQUE
	linha("Missao", `{Cenario.missao} Cada rodada dura {Invasao.duracaoRodada // 60} minutos.`, 18, 122, 52)

	local comecar = Estilo.botao("Comecar", "Começar")
	comecar.TextSize = 26
	comecar.TextColor3 = Estilo.FUNDO
	comecar.BackgroundColor3 = Estilo.DESTAQUE
	comecar.BackgroundTransparency = 0
	comecar.AnchorPoint = Vector2.new(0.5, 1)
	comecar.Position = UDim2.new(0.5, 0, 1, -40)
	comecar.Size = UDim2.fromOffset(240, 60)
	comecar.Parent = sombra
	comecar.Activated:Once(function()
		tela:Destroy()
		aoComecar()
	end)

	tela.Parent = interface
end

-- O nome do lugar aparece quando o OVNI nasce e some sozinho.
function Abertura.anunciar(interface: Instance)
	local tela = Instance.new("ScreenGui")
	tela.Name = "NomeDoLugar"
	tela.ResetOnSpawn = false

	local nome = Estilo.texto("Nome", string.upper(Cenario.nome), 56)
	nome.AnchorPoint = Vector2.new(0.5, 0)
	nome.Position = UDim2.new(0.5, 0, 0, 120)
	nome.Size = UDim2.new(1, -40, 0, 60)
	limitar(nome, 56)
	local borda = contornar(nome)
	nome.Parent = tela
	tela.Parent = interface

	task.delay(Cenario.segundosDoNome, function()
		TweenService:Create(borda, TweenInfo.new(1), { Transparency = 1 }):Play()
		local sumir = TweenService:Create(nome, TweenInfo.new(1), { TextTransparency = 1 })
		sumir.Completed:Once(function()
			tela:Destroy()
		end)
		sumir:Play()
	end)
end

return Abertura
