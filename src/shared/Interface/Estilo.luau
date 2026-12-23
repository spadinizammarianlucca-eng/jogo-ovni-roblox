--!strict
-- Peças iguais para todas as telas do jogo.

local Estilo = {}

Estilo.FUNDO = Color3.fromRGB(30, 35, 45)
Estilo.TEXTO = Color3.new(1, 1, 1)
Estilo.DESTAQUE = Color3.fromRGB(255, 220, 80)

function Estilo.arredondar(objeto: GuiObject, raio: number)
	local cantos = Instance.new("UICorner")
	cantos.CornerRadius = UDim.new(0, raio)
	cantos.Parent = objeto
end

function Estilo.texto(nome: string, texto: string, tamanho: number): TextLabel
	local rotulo = Instance.new("TextLabel")
	rotulo.Name = nome
	rotulo.Text = texto
	rotulo.TextSize = tamanho
	rotulo.Font = Enum.Font.GothamBold
	rotulo.TextColor3 = Estilo.TEXTO
	rotulo.TextWrapped = true
	rotulo.BackgroundTransparency = 1
	return rotulo
end

function Estilo.botao(nome: string, texto: string): TextButton
	local botao = Instance.new("TextButton")
	botao.Name = nome
	botao.Text = texto
	botao.TextSize = 18
	botao.Font = Enum.Font.GothamBold
	botao.TextColor3 = Estilo.TEXTO
	botao.BackgroundColor3 = Estilo.FUNDO
	botao.BackgroundTransparency = 0.25
	Estilo.arredondar(botao, 10)
	return botao
end

return Estilo
