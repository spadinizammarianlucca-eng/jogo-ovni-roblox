--!strict
-- Tela de escolha do OVNI (M03, refeita na M08). À esquerda, os OVNIs em grupos; à direita, o escolhido.
-- Aparece depois da escolha da equipe (M20) e pelo botão de trocar de nave.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Abertura = require(script.Parent.Abertura)
local Classes = require(script.Parent.Parent.Config.Classes)
local Equipes = require(script.Parent.Parent.Config.Equipes)
local EscolhaEquipe = require(script.Parent.EscolhaEquipe)
local Estilo = require(script.Parent.Estilo)
local Regras = require(script.Parent.Parent.Classes.Regras)
local vitrine = require(script.Parent.Vitrine)

-- Tamanho do painel antes de encolher para caber na tela.
local LARGURA, ALTURA = 900, 440
-- Os exclusivos (M17) formam um grupo só deles, no alto da lista.
local EXCLUSIVOS = -1
-- As naves da União da Terra (M20) também: elas não têm listras.
local TERRA = 10
local GRUPOS = {
	[EXCLUSIVOS] = "Exclusivos",
	[0] = "Sem listra",
	[1] = "1 listra",
	[3] = "3 listras",
	[5] = "5 listras",
	[TERRA] = "União da Terra",
}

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
fundo.BackgroundTransparency = 0.5
fundo.Parent = tela

local titulo = Estilo.texto("Titulo", "Escolha o seu OVNI", 34)
titulo.AnchorPoint = Vector2.new(0.5, 0.5)
titulo.Size = UDim2.new(1, -20, 0, 44)
titulo.Parent = fundo

local painel = Instance.new("Frame")
painel.Name = "Painel"
painel.AnchorPoint = Vector2.new(0.5, 0.5)
painel.Position = UDim2.fromScale(0.5, 0.5)
painel.Size = UDim2.fromOffset(LARGURA, ALTURA)
painel.BackgroundTransparency = 1
painel.Parent = fundo

-- Recorde e totais do jogador, embaixo do painel (M06).
local recorde = Estilo.texto("Recorde", "", 22)
recorde.AnchorPoint = Vector2.new(0.5, 0)
recorde.Size = UDim2.new(1, -20, 0, 28)
recorde.TextColor3 = Estilo.DESTAQUE
recorde.Parent = fundo

local totais = Estilo.texto("Totais", "", 16)
totais.AnchorPoint = Vector2.new(0.5, 0)
totais.Size = UDim2.new(1, -20, 0, 22)
totais.Parent = fundo

local escala = Instance.new("UIScale")
escala.Parent = painel
local function ajustar()
	local espaco = tela.AbsoluteSize
	if espaco.X > 0 and espaco.Y > 0 then
		escala.Scale = math.min(1, (espaco.X - 40) / LARGURA, (espaco.Y - 230) / ALTURA)
		local metade = ALTURA / 2 * escala.Scale
		titulo.Position = UDim2.new(0.5, 0, 0.5, -metade - 34)
		recorde.Position = UDim2.new(0.5, 0, 0.5, metade + 10)
		totais.Position = UDim2.new(0.5, 0, 0.5, metade + 40)
	end
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)

local voltar = Estilo.botao("Voltar", "Voltar")
voltar.AnchorPoint = Vector2.new(0.5, 1)
voltar.Position = UDim2.new(0.5, 90, 1, -16)
voltar.Size = UDim2.fromOffset(120, 40)
voltar.Parent = fundo

local trocarEquipe = Estilo.botao("TrocarEquipe", "Trocar equipe")
trocarEquipe.AnchorPoint = Vector2.new(0.5, 1)
trocarEquipe.Size = UDim2.fromOffset(150, 40)
trocarEquipe.Parent = fundo

local lista = Instance.new("ScrollingFrame")
lista.Name = "Lista"
lista.Size = UDim2.fromOffset(570, ALTURA)
lista.BackgroundTransparency = 1
lista.BorderSizePixel = 0
lista.ScrollBarThickness = 8
lista.ScrollingDirection = Enum.ScrollingDirection.Y
lista.CanvasSize = UDim2.new()
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.Parent = painel
local colunaGrupos = Instance.new("UIListLayout")
colunaGrupos.Padding = UDim.new(0, 8)
colunaGrupos.SortOrder = Enum.SortOrder.LayoutOrder
colunaGrupos.Parent = lista
-- Sem esta folga, a borda dos cartões da ponta seria cortada.
local folga = Instance.new("UIPadding")
folga.PaddingLeft = UDim.new(0, 4)
folga.PaddingTop = UDim.new(0, 4)
folga.PaddingBottom = UDim.new(0, 4)
folga.Parent = lista

local detalhes = Instance.new("Frame")
detalhes.Name = "Detalhes"
detalhes.Position = UDim2.fromOffset(585, 0)
detalhes.Size = UDim2.fromOffset(LARGURA - 585, ALTURA)
detalhes.BackgroundColor3 = Estilo.FUNDO
detalhes.BackgroundTransparency = 0.05
Estilo.arredondar(detalhes, 10)
detalhes.Parent = painel

local grande, mostrarGrande, girarGrande = vitrine("Modelo")
grande.Size = UDim2.new(1, 0, 0, 180)
grande.Parent = detalhes

local function linha(nome: string, tamanho: number, y: number, altura: number): TextLabel
	local rotulo = Estilo.texto(nome, "", tamanho)
	rotulo.Position = UDim2.fromOffset(12, y)
	rotulo.Size = UDim2.new(1, -24, 0, altura)
	rotulo.Parent = detalhes
	return rotulo
end
local nomeGrande = linha("Nome", 28, 178, 32)
local descricao = linha("Descricao", 16, 212, 38)
local numeros = linha("Numeros", 17, 254, 24)
local tiro = linha("Tiro", 17, 280, 24)
local poder = linha("Poder", 17, 308, 24)
local recarga = linha("Recarga", 14, 332, 20)

local jogar = Estilo.botao("Jogar", "Jogar")
jogar.TextSize = 24
jogar.TextColor3 = Estilo.FUNDO
jogar.BackgroundTransparency = 0
jogar.Position = UDim2.new(0, 20, 1, -66)
jogar.Size = UDim2.new(1, -40, 0, 50)
jogar.Parent = detalhes

local bordas: { [string]: UIStroke } = {}
local ultimos: { [string]: TextLabel } = {}
local selecionado = ""
local equipeAtual = Equipes[1]

local function selecionar(id: string)
	local classe = Regras.porId(Classes, id)
	if not classe or id == selecionado or Regras.equipeDe(Equipes, classe) ~= equipeAtual then
		return
	end
	selecionado = id
	for outro, borda in bordas do
		borda.Transparency = if outro == id then 0 else 1
	end
	local cor = Color3.fromRGB(table.unpack(classe.cor))
	nomeGrande.Text = if classe.exclusivo then `★ {classe.nome}` else classe.nome
	nomeGrande.TextColor3 = cor
	jogar.BackgroundColor3 = cor
	descricao.Text = classe.descricao
	numeros.Text = `Velocidade: {classe.velocidade}   Vida: {classe.vida}`
	tiro.Text = `Dano do tiro: {classe.tiro.dano}`
	poder.Text = `Poder (Q): {classe.poder.nome}`
	recarga.Text = `Usa a cada {classe.poder.recarga} segundos`
	mostrarGrande(id)
end

local function novoGrupo(grupo: number): Frame
	local cabecalho = Estilo.texto(`Titulo{grupo}`, GRUPOS[grupo] or `{grupo} listras`, 18)
	cabecalho.LayoutOrder = grupo * 2
	cabecalho.Size = UDim2.new(1, -16, 0, 24)
	cabecalho.TextXAlignment = Enum.TextXAlignment.Left
	cabecalho.Parent = lista
	local grade = Instance.new("Frame")
	grade.Name = `Grupo{grupo}`
	grade.LayoutOrder = grupo * 2 + 1
	grade.Size = UDim2.new(1, -16, 0, 0)
	grade.AutomaticSize = Enum.AutomaticSize.Y
	grade.BackgroundTransparency = 1
	grade.Parent = lista
	local organizar = Instance.new("UIGridLayout")
	organizar.CellSize = UDim2.fromOffset(128, 118)
	organizar.CellPadding = UDim2.fromOffset(8, 8)
	organizar.SortOrder = Enum.SortOrder.LayoutOrder
	organizar.Parent = grade
	return grade
end

local grupos: { [number]: Frame } = {}
local equipeDoGrupo: { [number]: any } = {}
for ordem, classe in Classes do
	local cor = Color3.fromRGB(table.unpack(classe.cor))
	local equipe = Regras.equipeDe(Equipes, classe)
	local qual = if classe.exclusivo then EXCLUSIVOS elseif equipe.id == "Terra" then TERRA else classe.listras
	local grupo = grupos[qual] or novoGrupo(qual)
	grupos[qual] = grupo
	equipeDoGrupo[qual] = equipe

	local cartao = Estilo.botao(classe.id, "")
	cartao.LayoutOrder = ordem
	cartao.BackgroundTransparency = 0.05
	cartao.Parent = grupo
	local borda = Instance.new("UIStroke")
	borda.Color = cor
	borda.Thickness = 3
	borda.Transparency = 1
	borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borda.Parent = cartao
	bordas[classe.id] = borda

	local miniatura, mostrarMiniatura = vitrine("Modelo")
	miniatura.Size = UDim2.new(1, 0, 1, -26)
	miniatura.Parent = cartao
	mostrarMiniatura(classe.id)

	local nome = Estilo.texto("Nome", classe.nome, 16)
	nome.Position = UDim2.new(0, 0, 1, -28)
	nome.Size = UDim2.new(1, 0, 0, 24)
	nome.TextColor3 = cor
	nome.Parent = cartao

	if classe.exclusivo then
		local selo = Estilo.texto("Exclusivo", "★", 14)
		selo.Position = UDim2.fromOffset(4, 4)
		selo.Size = UDim2.fromOffset(20, 18)
		selo.BackgroundTransparency = 0
		selo.BackgroundColor3 = Color3.fromRGB(255, 205, 70)
		selo.TextColor3 = Estilo.FUNDO
		Estilo.arredondar(selo, 6)
		selo.Parent = cartao
	end

	local ultimo = Estilo.texto("Ultimo", "Último usado", 11)
	ultimo.Position = UDim2.fromOffset(if classe.exclusivo then 28 else 4, 4)
	ultimo.Size = UDim2.fromOffset(84, 18)
	ultimo.BackgroundTransparency = 0
	ultimo.BackgroundColor3 = cor
	ultimo.TextColor3 = Estilo.FUNDO
	ultimo.Visible = false
	Estilo.arredondar(ultimo, 6)
	ultimo.Parent = cartao
	ultimos[classe.id] = ultimo

	cartao.Activated:Connect(function()
		selecionar(classe.id)
	end)
end

RunService.RenderStepped:Connect(function()
	if tela.Enabled then
		girarGrande(os.clock() * 0.6)
	end
end)

local esperando = false
jogar.Activated:Connect(function()
	if esperando then
		return
	end
	esperando = true
	escolher:FireServer(selecionado)
	-- Se o servidor recusar (pedidos rápidos demais), deixa tentar de novo.
	task.delay(1.5, function()
		esperando = false
	end)
end)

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
	if atributo == "UltimoOvni" then
		selecionar((jogador:GetAttribute("UltimoOvni") or "") :: string)
	end
end)
mostrarProgresso()

-- Mostra só as naves de uma equipe, com a última usada já marcada.
local function usarEquipe(equipe: any)
	equipeAtual = equipe
	titulo.Text = equipe.titulo
	lista.CanvasPosition = Vector2.zero
	for qual, grupo in grupos do
		local minha = equipeDoGrupo[qual] == equipe
		grupo.Visible = minha
		local cabecalho = lista:FindFirstChild(`Titulo{qual}`) :: TextLabel
		cabecalho.Visible = minha
	end
	for _, classe in Classes do
		if Regras.equipeDe(Equipes, classe) == equipe then
			selecionar(classe.id)
			break
		end
	end
	selecionar((jogador:GetAttribute("UltimoOvni") or "") :: string)
end
usarEquipe(equipeAtual)

local function mostrar()
	voltar.Visible = jogador.Character ~= nil
	trocarEquipe.Position = UDim2.new(0.5, if voltar.Visible then -60 else 0, 1, -16)
	tela.Enabled = true
	ajustar()
end
-- A equipe de verdade é a do servidor: quem só olhou o outro lado e voltou continua no seu.
local function minhaEquipe(): any
	return jogador.Team and Regras.porId(Equipes, jogador.Team:GetAttribute("Id")) or equipeAtual
end
trocar.Activated:Connect(function()
	if minhaEquipe() ~= equipeAtual then
		usarEquipe(minhaEquipe())
	end
	mostrar()
end)
jogador:GetPropertyChangedSignal("Team"):Connect(function()
	trocar.Text = minhaEquipe().trocar
end)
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

local interface = jogador:WaitForChild("PlayerGui")
local anunciou = false
jogador.CharacterAdded:Connect(function()
	esperando = false
	tela.Enabled = false
	camera(Enum.CameraType.Custom)
	if not anunciou then
		anunciou = true
		Abertura.anunciar(interface)
	end
end)

barra.Parent = interface
tela.Parent = interface

local mostrarEquipes = EscolhaEquipe.criar(interface, function(equipe)
	usarEquipe(equipe)
	mostrar()
end)
trocarEquipe.Activated:Connect(function()
	tela.Enabled = false
	mostrarEquipes()
end)

if not jogador.Character then
	Abertura.mostrar(interface, mostrarEquipes)
	-- Até escolher, a câmera dá a volta na cidade. O Roblox pode trocar a câmera no começo, então insiste.
	task.spawn(function()
		local comeco = os.clock()
		while not jogador.Character do
			local atual = camera(Enum.CameraType.Scriptable)
			if atual then
				atual.CFrame = Abertura.camera(os.clock() - comeco)
			end
			RunService.RenderStepped:Wait()
		end
		camera(Enum.CameraType.Custom)
	end)
end
