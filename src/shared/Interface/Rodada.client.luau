--!strict
-- Relógio, pontos das equipes e do jogador, mira e placar da rodada (M04, M21, M22). Só lê o que o servidor manda.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ConfigTecnologia = require(script.Parent.Parent.Config.Tecnologia)
local Equipes = require(script.Parent.Parent.Config.Equipes)
local Estilo = require(script.Parent.Estilo)
local Regras = require(script.Parent.Parent.Invasao.Regras)
local RegrasClasses = require(script.Parent.Parent.Classes.Regras)
local RegrasTecnologia = require(script.Parent.Parent.Batalha.Tecnologia)

local MAX_LINHAS = 8

local jogador = Players.LocalPlayer
local interface = jogador:WaitForChild("PlayerGui")
local rodada = ReplicatedStorage:WaitForChild("Rodada")

local tela = Instance.new("ScreenGui")
tela.Name = "Rodada"
tela.ResetOnSpawn = false

local caixa = Instance.new("Frame")
caixa.Name = "Caixa"
caixa.AnchorPoint = Vector2.new(0.5, 0)
caixa.Position = UDim2.new(0.5, 0, 0, 8)
caixa.Size = UDim2.fromOffset(420, 94)
caixa.BackgroundColor3 = Estilo.FUNDO
caixa.BackgroundTransparency = 0.25
Estilo.arredondar(caixa, 10)
caixa.Parent = tela

local relogio = Estilo.texto("Relogio", "", 26)
relogio.Position = UDim2.new(0.5, -50, 0, 4)
relogio.Size = UDim2.fromOffset(100, 34)
relogio.Parent = caixa

-- Uma equipe de cada lado do relógio: o nome em cima e os pontos embaixo.
local function mostrarEquipes(pai: Instance, y: number, tamanho: number): () -> ()
	local numeros = {}
	for n, equipe in Equipes do
		local cor = Color3.fromRGB(table.unpack(equipe.cor))
		local lado = Instance.new("Frame")
		lado.Name = equipe.id
		lado.BackgroundTransparency = 1
		lado.Position = if n == 1 then UDim2.fromOffset(6, y) else UDim2.new(1, -161, 0, y)
		lado.Size = UDim2.fromOffset(155, 22 + tamanho)
		local nome = Estilo.texto("Nome", equipe.nome, 15)
		nome.Size = UDim2.new(1, 0, 0, 18)
		nome.TextColor3 = cor
		nome.Parent = lado
		local numero = Estilo.texto("Pontos", "0", tamanho)
		numero.Position = UDim2.fromOffset(0, 18)
		numero.Size = UDim2.new(1, 0, 0, tamanho + 4)
		numero.TextColor3 = cor
		numero.Parent = lado
		lado.Parent = pai
		numeros[equipe.id] = numero
	end
	return function()
		for id, numero in numeros do
			numero.Text = tostring(rodada:GetAttribute(`Pontos{id}`) or 0)
		end
	end
end
local atualizarTopo = mostrarEquipes(caixa, 6, 26)

local pontos = Estilo.texto("Pontos", "", 15)
pontos.Position = UDim2.new(0.5, -70, 0, 38)
pontos.Size = UDim2.fromOffset(140, 20)
pontos.TextColor3 = Estilo.DESTAQUE
pontos.Parent = caixa

-- Barra da tecnologia que a União da Terra capturou (M22). As duas equipes veem.
local barra = Instance.new("Frame")
barra.Name = "Tecnologia"
barra.Position = UDim2.fromOffset(12, 68)
barra.Size = UDim2.new(1, -24, 0, 18)
barra.BackgroundColor3 = Color3.fromRGB(15, 18, 25)
barra.BorderSizePixel = 0
Estilo.arredondar(barra, 6)
barra.Parent = caixa
local cheia = Instance.new("Frame")
cheia.Name = "Cheia"
cheia.BackgroundColor3 = Color3.fromRGB(35, 125, 165)
cheia.BorderSizePixel = 0
Estilo.arredondar(cheia, 6)
cheia.Parent = barra
local textoBarra = Estilo.texto("Texto", "", 13)
textoBarra.Size = UDim2.fromScale(1, 1)
textoBarra.Parent = barra

local function atualizarTecnologia()
	local pedacos = (rodada:GetAttribute("Pedacos") or 0) :: number
	local nivel = RegrasTecnologia.nivel(ConfigTecnologia, pedacos)
	local proximo = ConfigTecnologia.niveis[nivel + 1]
	cheia.Size = UDim2.fromScale(RegrasTecnologia.progresso(ConfigTecnologia, pedacos), 1)
	textoBarra.Text = if proximo
		then `Tecnologia da Terra: nível {nivel} (pedaços: {pedacos} de {proximo})`
		else `Tecnologia da Terra: nível {nivel}, o máximo!`
end

tela.Parent = interface

-- A mira fica no meio exato da tela, que é para onde o tiro vai.
local telaMira = Instance.new("ScreenGui")
telaMira.Name = "Mira"
telaMira.ResetOnSpawn = false
telaMira.IgnoreGuiInset = true
local mira = Instance.new("Frame")
mira.Name = "Circulo"
mira.AnchorPoint = Vector2.new(0.5, 0.5)
mira.Position = UDim2.fromScale(0.5, 0.5)
mira.Size = UDim2.fromOffset(18, 18)
mira.BackgroundTransparency = 1
Estilo.arredondar(mira, 9)
local anel = Instance.new("UIStroke")
anel.Color = Estilo.TEXTO
anel.Thickness = 2
anel.Parent = mira
mira.Parent = telaMira
telaMira.Parent = interface

local telaPlacar = Instance.new("ScreenGui")
telaPlacar.Name = "Placar"
telaPlacar.ResetOnSpawn = false
telaPlacar.DisplayOrder = 5
telaPlacar.Enabled = false

local quadro = Instance.new("Frame")
quadro.Name = "Quadro"
quadro.AnchorPoint = Vector2.new(0.5, 0.5)
quadro.Position = UDim2.fromScale(0.5, 0.5)
quadro.Size = UDim2.fromOffset(440, 210 + MAX_LINHAS * 30)
quadro.BackgroundColor3 = Estilo.FUNDO
quadro.BackgroundTransparency = 0.1
Estilo.arredondar(quadro, 14)
quadro.Parent = telaPlacar

local titulo = Estilo.texto("Titulo", "Fim da rodada!", 30)
titulo.Position = UDim2.fromOffset(0, 14)
titulo.Size = UDim2.new(1, 0, 0, 40)
titulo.Parent = quadro

local atualizarPlacar = mostrarEquipes(quadro, 58, 30)

local proxima = Estilo.texto("Proxima", "", 16)
proxima.AnchorPoint = Vector2.new(0, 1)
proxima.Position = UDim2.new(0, 0, 1, -12)
proxima.Size = UDim2.new(1, 0, 0, 24)
proxima.Parent = quadro

local meuRecorde = Estilo.texto("Recorde", "", 16)
meuRecorde.AnchorPoint = Vector2.new(0, 1)
meuRecorde.Position = UDim2.new(0, 0, 1, -36)
meuRecorde.Size = UDim2.new(1, 0, 0, 24)
meuRecorde.TextColor3 = Estilo.DESTAQUE
meuRecorde.Parent = quadro

local linhas: { TextLabel } = {}
for n = 1, MAX_LINHAS do
	local linha = Estilo.texto(`Linha{n}`, "", 18)
	linha.Position = UDim2.fromOffset(16, 116 + n * 30 - 24)
	linha.Size = UDim2.new(1, -32, 0, 28)
	linha.Parent = quadro
	linhas[n] = linha
end
telaPlacar.Parent = interface

local function preencherPlacar()
	local lista = {}
	for _, outro in Players:GetPlayers() do
		table.insert(lista, {
			nome = outro.DisplayName,
			pontos = (outro:GetAttribute("Pontos") or 0) :: number,
			predios = (outro:GetAttribute("Predios") or 0) :: number,
			eu = outro == jogador,
		})
	end
	local ordenada = Regras.ordenarPlacar(lista) :: { any }
	for n, linha in linhas do
		local dados = ordenada[n]
		linha.Visible = dados ~= nil
		if dados then
			linha.Text = `{n}º  {dados.nome}: {dados.pontos} pontos (destruiu {dados.predios})`
			linha.TextColor3 = if dados.eu then Estilo.DESTAQUE else Estilo.TEXTO
		end
	end
end

RunService.RenderStepped:Connect(function()
	local fase = rodada:GetAttribute("Fase")
	local falta = ((rodada:GetAttribute("TerminaEm") or 0) :: number) - workspace:GetServerTimeNow()
	local jogando = jogador.Character ~= nil

	tela.Enabled = jogando and fase == "Jogando"
	telaMira.Enabled = tela.Enabled
	telaPlacar.Enabled = jogando and fase == "Placar"
	if tela.Enabled then
		relogio.Text = Regras.relogio(falta)
		relogio.TextColor3 = if falta <= 10 then Color3.fromRGB(255, 80, 70) else Estilo.TEXTO
		pontos.Text = `Você: {jogador:GetAttribute("Pontos") or 0}`
		atualizarTopo()
		atualizarTecnologia()
	elseif telaPlacar.Enabled then
		preencherPlacar()
		atualizarPlacar()
		local vencedor = RegrasClasses.porId(Equipes, rodada:GetAttribute("Vencedor"))
		titulo.Text = if vencedor then vencedor.venceu else "Empate!"
		titulo.TextColor3 = if vencedor then Color3.fromRGB(table.unpack(vencedor.cor)) else Estilo.TEXTO
		local novo = jogador:GetAttribute("NovoRecorde") == true
		if jogador:GetAttribute("Progresso") == "Falhou" then
			meuRecorde.Text = "Não consegui salvar seu progresso"
		else
			local recorde = jogador:GetAttribute("Recorde") or 0
			meuRecorde.Text = if novo then `Novo recorde: {recorde} pontos!` else `Seu recorde: {recorde} pontos`
		end
		proxima.Text = `Próxima rodada em {math.max(0, math.ceil(falta))}s`
	end
end)
