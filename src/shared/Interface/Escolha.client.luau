--!strict
-- Tela de escolha do OVNI (M03). Aparece ao entrar e pelo botão "Trocar OVNI".

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(script.Parent.Parent.Config.Classes)
local Estilo = require(script.Parent.Estilo)

local jogador = Players.LocalPlayer
local escolher = ReplicatedStorage:WaitForChild("EscolherClasse") :: RemoteEvent

local tela = Instance.new("ScreenGui")
tela.Name = "Escolha"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
tela.DisplayOrder = 10
tela.Enabled = false

-- Cobre a tela toda para não apertar os botões de baixo sem querer.
local fundo = Instance.new("TextButton")
fundo.Name = "Fundo"
fundo.Text = ""
fundo.AutoButtonColor = false
fundo.Selectable = false
fundo.Size = UDim2.fromScale(1, 1)
fundo.BackgroundColor3 = Color3.fromRGB(8, 10, 20)
fundo.BackgroundTransparency = 0.35
fundo.Parent = tela

local titulo = Estilo.texto("Titulo", "Escolha o seu OVNI", 34)
titulo.AnchorPoint = Vector2.new(0.5, 0.5)
titulo.Position = UDim2.new(0.5, 0, 0.5, -205)
titulo.Size = UDim2.new(1, -20, 0, 44)
titulo.Parent = fundo

local cartoes = Instance.new("Frame")
cartoes.Name = "Cartoes"
cartoes.AnchorPoint = Vector2.new(0.5, 0.5)
cartoes.Position = UDim2.fromScale(0.5, 0.5)
cartoes.Size = UDim2.fromOffset(#Classes * 240 - 20, 330)
cartoes.BackgroundTransparency = 1
cartoes.Parent = fundo

-- Recorde e totais do jogador, embaixo dos cartões (M06).
local recorde = Estilo.texto("Recorde", "", 22)
recorde.AnchorPoint = Vector2.new(0.5, 0)
recorde.Size = UDim2.new(1, -20, 0, 28)
recorde.TextColor3 = Estilo.DESTAQUE
recorde.Parent = fundo

local totais = Estilo.texto("Totais", "", 16)
totais.AnchorPoint = Vector2.new(0.5, 0)
totais.Size = UDim2.new(1, -20, 0, 22)
totais.Parent = fundo

local lista = Instance.new("UIListLayout")
lista.FillDirection = Enum.FillDirection.Horizontal
lista.Padding = UDim.new(0, 20)
lista.SortOrder = Enum.SortOrder.LayoutOrder
lista.Parent = cartoes

-- Em telas pequenas, encolhe os cartões para caberem.
local escala = Instance.new("UIScale")
escala.Parent = cartoes
local function ajustar()
	local espaco = tela.AbsoluteSize
	if espaco.X > 0 and espaco.Y > 0 then
		escala.Scale = math.min(1, (espaco.X - 40) / (#Classes * 240 - 20), (espaco.Y - 230) / 330)
		titulo.Position = UDim2.new(0.5, 0, 0.5, -165 * escala.Scale - 40)
		recorde.Position = UDim2.new(0.5, 0, 0.5, 165 * escala.Scale + 12)
		totais.Position = UDim2.new(0.5, 0, 0.5, 165 * escala.Scale + 42)
	end
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)

local voltar = Estilo.botao("Voltar", "Voltar")
voltar.AnchorPoint = Vector2.new(0.5, 1)
voltar.Position = UDim2.new(0.5, 0, 1, -16)
voltar.Size = UDim2.fromOffset(120, 40)
voltar.Parent = fundo

local esperando = false
local ultimos: { [string]: TextLabel } = {}

for ordem, classe in Classes do
	local cor = Color3.fromRGB(table.unpack(classe.cor))
	local cartao = Estilo.botao(classe.id, "")
	cartao.LayoutOrder = ordem
	cartao.Size = UDim2.fromOffset(220, 330)
	cartao.BackgroundTransparency = 0.05
	cartao.Parent = cartoes

	local borda = Instance.new("UIStroke")
	borda.Color = cor
	borda.Thickness = 3
	borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borda.Parent = cartao

	local function linha(nome: string, texto: string, tamanho: number, y: number, altura: number): TextLabel
		local rotulo = Estilo.texto(nome, texto, tamanho)
		rotulo.Position = UDim2.fromOffset(12, y)
		rotulo.Size = UDim2.new(1, -24, 0, altura)
		rotulo.Parent = cartao
		return rotulo
	end
	linha("Nome", classe.id, 28, 14, 34).TextColor3 = cor
	linha("Descricao", classe.descricao, 16, 54, 44)
	linha("Velocidade", `Velocidade: {classe.velocidade}`, 18, 112, 24)
	linha("Vida", `Vida: {classe.vida}`, 18, 142, 24)
	linha("Poder", `Poder (tecla Q):\n{classe.poder.nome}`, 18, 180, 66)
	linha("Recarga", `Usa a cada {classe.poder.recarga} segundos`, 14, 250, 20)
	linha("Jogar", "Clique para jogar", 16, 288, 26).TextColor3 = cor

	local ultimo = Estilo.texto("Ultimo", "Último usado", 14)
	ultimo.AnchorPoint = Vector2.new(0.5, 0.5)
	ultimo.Position = UDim2.fromScale(0.5, 0)
	ultimo.Size = UDim2.fromOffset(120, 22)
	ultimo.BackgroundTransparency = 0
	ultimo.BackgroundColor3 = cor
	ultimo.TextColor3 = Estilo.FUNDO
	ultimo.Visible = false
	Estilo.arredondar(ultimo, 8)
	ultimo.Parent = cartao
	ultimos[classe.id] = ultimo
	cartao.Activated:Connect(function()
		if esperando then
			return
		end
		esperando = true
		escolher:FireServer(classe.id)
		-- Se o servidor recusar (pedidos rápidos demais), deixa tentar de novo.
		task.delay(1.5, function()
			esperando = false
		end)
	end)
end

local barra = Instance.new("ScreenGui")
barra.Name = "Trocar"
barra.ResetOnSpawn = false
local trocar = Estilo.botao("Botao", "Trocar OVNI")
trocar.AnchorPoint = Vector2.new(0, 1)
trocar.Position = UDim2.new(0, 148, 1, -16)
trocar.Size = UDim2.fromOffset(130, 40)
trocar.Parent = barra

local function numero(atributo: string): number
	return (jogador:GetAttribute(atributo) or 0) :: number
end

local function mostrarProgresso()
	local situacao = jogador:GetAttribute("Progresso")
	local temDados = jogador:GetAttribute("Recorde") ~= nil
	if temDados then
		recorde.Text = `Seu recorde: {numero("Recorde")} pontos`
		totais.Text =
			`Pontos no total: {numero("TotalPontos")}  |  Alvos destruídos: {numero("TotalDestruidos")}  |  Rodadas: {numero(
				"TotalRodadas"
			)}`
	else
		recorde.Text = if situacao == "Falhou" then "Não consegui abrir seu progresso" else "Abrindo seu progresso..."
		totais.Text = ""
	end
	if situacao == "Falhou" then
		totais.Text = "Você pode jogar, mas talvez esta partida não seja salva."
	end
	for id, ultimo in ultimos do
		ultimo.Visible = jogador:GetAttribute("UltimoOvni") == id
	end
end
jogador.AttributeChanged:Connect(function(atributo)
	if atributo ~= "Pontos" and atributo ~= "Predios" then
		mostrarProgresso()
	end
end)
mostrarProgresso()

local function mostrar()
	voltar.Visible = jogador.Character ~= nil
	tela.Enabled = true
	ajustar()
end
trocar.Activated:Connect(mostrar)
voltar.Activated:Connect(function()
	tela.Enabled = false
end)

local function camera(tipo: Enum.CameraType)
	local atual = workspace.CurrentCamera
	if atual then
		atual.CameraType = tipo
	end
	return atual
end

jogador.CharacterAdded:Connect(function()
	esperando = false
	tela.Enabled = false
	camera(Enum.CameraType.Custom)
end)

local interface = jogador:WaitForChild("PlayerGui")
barra.Parent = interface
tela.Parent = interface

if not jogador.Character then
	mostrar()
	-- Enquanto escolhe, mostra a cidade de cima. O Roblox pode trocar a câmera no começo, então insiste.
	task.spawn(function()
		while not jogador.Character do
			local atual = camera(Enum.CameraType.Scriptable)
			if atual then
				atual.CFrame = CFrame.lookAt(Vector3.new(330, 260, 330), Vector3.new(0, 20, 0))
			end
			task.wait(0.2)
		end
		camera(Enum.CameraType.Custom)
	end)
end
