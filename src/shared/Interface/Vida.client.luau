--!strict
-- Barra de vida do OVNI e avisos da defesa (M05). Só lê o que o servidor manda.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Equipes = require(script.Parent.Parent.Config.Equipes)
local Estilo = require(script.Parent.Estilo)
local Regras = require(script.Parent.Parent.Classes.Regras)

local VERMELHO = Color3.fromRGB(255, 80, 70)
local VERDE = Color3.fromRGB(90, 230, 120)
local SEGUNDOS_DO_AVISO = 3

local jogador = Players.LocalPlayer
local rodada = ReplicatedStorage:WaitForChild("Rodada")

local tela = Instance.new("ScreenGui")
tela.Name = "Vida"
tela.ResetOnSpawn = false
tela.Enabled = false

local caixa = Instance.new("Frame")
caixa.Name = "Caixa"
caixa.AnchorPoint = Vector2.new(0.5, 1)
caixa.Position = UDim2.new(0.5, 0, 1, -76)
caixa.Size = UDim2.fromOffset(290, 26)
caixa.BackgroundColor3 = Estilo.FUNDO
caixa.BackgroundTransparency = 0.25
Estilo.arredondar(caixa, 8)
caixa.Parent = tela

local cheio = Instance.new("Frame")
cheio.Name = "Cheio"
cheio.BackgroundTransparency = 0.3
cheio.BorderSizePixel = 0
Estilo.arredondar(cheio, 8)
cheio.Parent = caixa

local rotulo = Estilo.texto("Texto", "", 16)
rotulo.Size = UDim2.fromScale(1, 1)
rotulo.Parent = caixa

local aviso = Estilo.texto("Aviso", "", 28)
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 112)
aviso.Size = UDim2.new(1, -20, 0, 40)
aviso.TextColor3 = VERMELHO
aviso.TextStrokeTransparency = 0.3
aviso.Parent = tela

-- A borda da tela fica vermelha quando o OVNI leva um tiro.
local dor = Instance.new("Frame")
dor.Name = "Dor"
dor.Size = UDim2.fromScale(1, 1)
dor.BackgroundTransparency = 1
local borda = Instance.new("UIStroke")
borda.BorderStrokePosition = Enum.BorderStrokePosition.Inner
borda.Color = VERMELHO
borda.Thickness = 14
borda.Transparency = 1
borda.Parent = dor
dor.Parent = tela

tela.Parent = jogador:WaitForChild("PlayerGui")

-- A barra de vida padrão do Roblox ficaria repetida.
task.spawn(function()
	for _ = 1, 20 do
		if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Health, false) then
			return
		end
		task.wait(0.5)
	end
end)

local avisoAte = 0
local textoAviso = ""
local corAviso = VERMELHO
local function avisar(texto: string, cor: Color3)
	textoAviso, corAviso, avisoAte = texto, cor, os.clock() + SEGUNDOS_DO_AVISO
end
rodada:GetAttributeChangedSignal("Nivel"):Connect(function()
	-- Só interessa a quem as torres atacam (M20).
	local equipe = jogador.Team and Regras.porId(Equipes, jogador.Team:GetAttribute("Id"))
	if ((rodada:GetAttribute("Nivel") or 1) :: number) > 1 and equipe and equipe.atacaCidade then
		avisar("Cuidado: mais torres!", VERMELHO)
	end
end)
rodada:GetAttributeChangedSignal("Tecnologia"):Connect(function()
	local nivel = (rodada:GetAttribute("Tecnologia") or 0) :: number
	local equipe = jogador.Team and Regras.porId(Equipes, jogador.Team:GetAttribute("Id"))
	if nivel <= 0 or not equipe then
		return
	end
	if equipe.capturaPedacos then
		avisar(`Tecnologia nível {nivel}! Tiros e vida mais fortes`, VERDE)
	else
		avisar(`Cuidado: a Terra chegou à tecnologia nível {nivel}!`, VERMELHO)
	end
end)

-- O cargueiro dos invasores (M23): o texto para eles e o texto para a Terra.
local AVISOS_CARGUEIRO: { [string]: { string } } = {
	Chegando = { "Reforço! O cargueiro veio ajudar!", "Perigo! Um cargueiro gigante está chegando!" },
	Portoes = { "Os portões abriram: lá vem o enxame!", "Os portões abriram: derrube as navezinhas!" },
	Partindo = { "O cargueiro vai embora", "O cargueiro vai embora" },
}
rodada:GetAttributeChangedSignal("CargueiroFase"):Connect(function()
	local textos = AVISOS_CARGUEIRO[rodada:GetAttribute("CargueiroFase") :: string]
	local equipe = jogador.Team and Regras.porId(Equipes, jogador.Team:GetAttribute("Id"))
	if textos and equipe then
		local invasor = equipe.atacaCidade
		avisar(textos[if invasor then 1 else 2], if invasor then VERDE else VERMELHO)
	end
end)

-- A batalha das naves-mãe (M24): o texto para a equipe que ela veio defender e o texto para a outra.
local AVISOS_MAE: { [string]: { string } } = {
	Chegando = { "Nossa nave-mãe veio nos proteger!", "Perigo! A nave-mãe inimiga chegou!" },
	Rival = { "A nave-mãe inimiga chegou! Escudo ligado!", "Nossa nave-mãe chegou para o ataque!" },
	Evacuando = { "Destrua a nave-mãe deles antes do laser!", "Proteja a nossa nave-mãe até o laser!" },
	Laser = { "LASER GIGANTE! Saia da frente!", "LASER GIGANTE!" },
	Perdeu = { "Nossa nave-mãe foi destruída!", "Destruímos a nave-mãe deles!" },
	Salvou = { "Vitória! Nossa nave-mãe foi salva!", "Nossa nave-mãe foi destruída!" },
}
rodada:GetAttributeChangedSignal("MaeFase"):Connect(function()
	local fase = rodada:GetAttribute("MaeFase") :: string
	local salva = rodada:GetAttribute("MaeSalva") == true
	local textos = AVISOS_MAE[if fase == "Queda" then (if salva then "Salvou" else "Perdeu") else fase]
	local id = jogador.Team and jogador.Team:GetAttribute("Id")
	if textos and id then
		local defende = id == rodada:GetAttribute("MaeDefesa")
		local bom = if fase == "Queda" then defende == salva else defende == (fase == "Chegando")
		avisar(textos[if defende then 1 else 2], if bom then VERDE else VERMELHO)
	end
end)

local ultimaVida = 0
RunService.RenderStepped:Connect(function(dt)
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	tela.Enabled = humanoide ~= nil and rodada:GetAttribute("Fase") ~= "Placar"
	if not humanoide then
		return
	end

	aviso.TextColor3 = VERMELHO
	local vida, vidaMax = humanoide.Health, humanoide.MaxHealth
	if vida < ultimaVida then
		borda.Transparency = 0.2
	end
	ultimaVida = vida
	borda.Transparency = math.min(1, borda.Transparency + dt * 2)

	local parte = math.clamp(vida / vidaMax, 0, 1)
	cheio.Size = UDim2.fromScale(parte, 1)
	cheio.BackgroundColor3 = VERMELHO:Lerp(VERDE, parte)
	rotulo.Text = `Vida: {math.ceil(vida)} / {vidaMax}`

	if vida <= 0 then
		local falta = ((jogador:GetAttribute("VoltaEm") or 0) :: number) - workspace:GetServerTimeNow()
		aviso.Text = `Sua nave explodiu! Voltando em {math.max(0, math.ceil(falta))}s`
	elseif os.clock() < avisoAte then
		aviso.Text = textoAviso
		aviso.TextColor3 = corAviso
	elseif (personagem :: Model):FindFirstChildOfClass("ForceField") then
		aviso.Text = "Protegido"
		aviso.TextColor3 = VERDE
	else
		aviso.Text = ""
	end
end)
