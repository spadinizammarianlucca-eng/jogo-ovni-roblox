--!strict
-- Tela que pergunta o lado do jogador (M20): um cartão para cada equipe de Config/Equipes.

local Classes = require(script.Parent.Parent.Config.Classes)
local Equipes = require(script.Parent.Parent.Config.Equipes)
local Estilo = require(script.Parent.Estilo)
local Regras = require(script.Parent.Parent.Classes.Regras)
local vitrine = require(script.Parent.Vitrine)

local LARGURA_CARTAO, ALTURA = 420, 420
local ESPACO = 30

local EscolhaEquipe = {}

local function contar(equipe: any): number
	local quantas = 0
	for _, classe in Classes do
		if Regras.equipeDe(Equipes, classe) == equipe then
			quantas += 1
		end
	end
	return quantas
end

-- Devolve a função que mostra a tela. Ela some sozinha quando o jogador escolhe.
function EscolhaEquipe.criar(interface: Instance, aoEscolher: (equipe: any) -> ()): () -> ()
	local tela = Instance.new("ScreenGui")
	tela.Name = "Equipe"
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

	local titulo = Estilo.texto("Titulo", "Escolha o seu lado", 34)
	titulo.AnchorPoint = Vector2.new(0.5, 0.5)
	titulo.Size = UDim2.new(1, -20, 0, 44)
	titulo.Parent = fundo

	local largura = #Equipes * (LARGURA_CARTAO + ESPACO) - ESPACO
	local painel = Instance.new("Frame")
	painel.Name = "Painel"
	painel.AnchorPoint = Vector2.new(0.5, 0.5)
	painel.Position = UDim2.fromScale(0.5, 0.5)
	painel.Size = UDim2.fromOffset(largura, ALTURA)
	painel.BackgroundTransparency = 1
	painel.Parent = fundo

	local escala = Instance.new("UIScale")
	escala.Parent = painel
	local function ajustar()
		local espaco = tela.AbsoluteSize
		if espaco.X > 0 and espaco.Y > 0 then
			escala.Scale = math.min(1, (espaco.X - 40) / largura, (espaco.Y - 150) / ALTURA)
			titulo.Position = UDim2.new(0.5, 0, 0.5, -ALTURA / 2 * escala.Scale - 34)
		end
	end
	tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)

	for n, equipe in Equipes do
		local cor = Color3.fromRGB(table.unpack(equipe.cor))
		local cartao = Instance.new("Frame")
		cartao.Name = equipe.id
		cartao.Position = UDim2.fromOffset((n - 1) * (LARGURA_CARTAO + ESPACO), 0)
		cartao.Size = UDim2.fromOffset(LARGURA_CARTAO, ALTURA)
		cartao.BackgroundColor3 = Estilo.FUNDO
		cartao.BackgroundTransparency = 0.05
		Estilo.arredondar(cartao, 12)
		local borda = Instance.new("UIStroke")
		borda.Color = cor
		borda.Thickness = 3
		borda.Parent = cartao
		cartao.Parent = painel

		local janela, mostrarModelo = vitrine("Modelo")
		janela.Size = UDim2.new(1, 0, 0, 190)
		janela.Parent = cartao
		mostrarModelo(equipe.vitrine)

		local function linha(nome: string, texto: string, tamanho: number, y: number, altura: number): TextLabel
			local rotulo = Estilo.texto(nome, texto, tamanho)
			rotulo.Position = UDim2.fromOffset(20, y)
			rotulo.Size = UDim2.new(1, -40, 0, altura)
			rotulo.Parent = cartao
			return rotulo
		end
		linha("Nome", equipe.nome, 30, 190, 36).TextColor3 = cor
		linha("Descricao", equipe.descricao, 17, 228, 24)
		linha("Missao", equipe.missao, 16, 256, 42)
		linha("Naves", `{contar(equipe)} naves`, 16, 304, 22).TextColor3 = Estilo.DESTAQUE

		local botao = Estilo.botao("Escolher", "Escolher")
		botao.TextSize = 24
		botao.TextColor3 = Estilo.FUNDO
		botao.BackgroundColor3 = cor
		botao.BackgroundTransparency = 0
		botao.Position = UDim2.new(0, 20, 1, -70)
		botao.Size = UDim2.new(1, -40, 0, 54)
		botao.Parent = cartao
		botao.Activated:Connect(function()
			tela.Enabled = false
			aoEscolher(equipe)
		end)
	end
	tela.Parent = interface

	return function()
		tela.Enabled = true
		ajustar()
	end
end

return EscolhaEquipe
