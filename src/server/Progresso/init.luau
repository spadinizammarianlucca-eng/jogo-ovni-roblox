--!strict
-- Progresso salvo dos jogadores (M06): carrega ao entrar, salva no fim da rodada, ao sair e quando
-- o servidor fecha. O cliente só lê os atributos do jogador:
--   Progresso ("Carregando", "Pronto" ou "Falhou"), Recorde, TotalPontos, TotalDestruidos,
--   TotalRodadas, UltimoOvni e NovoRecorde.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Cofre = require(script.Cofre)
local Regras = require(script.Regras)
local abrirLoja = require(script.Loja)

-- O Roblox dá 30 segundos para o servidor fechar.
local ESPERA_AO_FECHAR = 25

local Progresso = {}

local ambiente: Cofre.Ambiente? = nil
local cofres: { [Player]: Cofre.Cofre } = {}
-- Quem já teve os pontos desta rodada somados: sair durante o placar não pode somar de novo.
local somados: { [Player]: boolean } = {}
local salvamentos = 0

local function mostrar(jogador: Player, cofre: Cofre.Cofre)
	local dados = cofre:ver()
	if not dados then
		return
	end
	jogador:SetAttribute("Recorde", dados.recorde)
	jogador:SetAttribute("TotalPontos", dados.pontos)
	jogador:SetAttribute("TotalDestruidos", dados.destruidos)
	jogador:SetAttribute("TotalRodadas", dados.rodadas)
	jogador:SetAttribute("UltimoOvni", dados.ovni)
end

local function salvar(jogador: Player, cofre: Cofre.Cofre)
	salvamentos += 1
	local ok = cofre:salvar()
	salvamentos -= 1
	if not ok then
		warn(`[Progresso] não consegui salvar {cofre.chave}: {cofre.ultimoErro}`)
	end
	if jogador.Parent then
		jogador:SetAttribute("Progresso", if ok and cofre.dados then "Pronto" else "Falhou")
		mostrar(jogador, cofre)
	end
end

local function aoEntrar(jogador: Player)
	if cofres[jogador] then
		return
	end
	if not ambiente then
		jogador:SetAttribute("Progresso", "Falhou")
		return
	end
	local cofre = Cofre.novo(ambiente, jogador.UserId)
	cofres[jogador] = cofre
	jogador:SetAttribute("Progresso", "Carregando")
	local ok = cofre:carregar()
	if not ok then
		warn(`[Progresso] não consegui carregar {cofre.chave}: {cofre.ultimoErro}`)
	end
	if jogador.Parent then
		jogador:SetAttribute("Progresso", if ok then "Pronto" else "Falhou")
		mostrar(jogador, cofre)
	end
end

local function somarRodada(jogador: Player, terminou: boolean)
	local cofre = cofres[jogador]
	if not cofre or somados[jogador] then
		return
	end
	somados[jogador] = true
	local pontos = (jogador:GetAttribute("Pontos") or 0) :: number
	local destruidos = (jogador:GetAttribute("Predios") or 0) :: number
	local antes = cofre:ver()
	-- Sem saber o recorde antigo, não dá para dizer que é um recorde novo.
	jogador:SetAttribute("NovoRecorde", antes ~= nil and pontos > antes.recorde)
	cofre:somar(Regras.daRodada(pontos, destruidos, terminou))
	mostrar(jogador, cofre)
end

local function aoSair(jogador: Player)
	local cofre = cofres[jogador]
	if cofre then
		somarRodada(jogador, false)
		cofres[jogador] = nil
		somados[jogador] = nil
		salvar(jogador, cofre)
	end
end

function Progresso.escolheu(jogador: Player, ovni: string)
	local cofre = cofres[jogador]
	if not cofre then
		return
	end
	local dados = cofre:ver()
	if dados and dados.ovni == ovni then
		return
	end
	local ganho = Regras.semGanho()
	ganho.ovni = ovni
	cofre:somar(ganho)
	mostrar(jogador, cofre)
end

function Progresso.comecoDaRodada()
	table.clear(somados)
	for _, jogador in Players:GetPlayers() do
		jogador:SetAttribute("NovoRecorde", false)
	end
end

function Progresso.fimDaRodada()
	for _, jogador in Players:GetPlayers() do
		-- Quem ainda está na tela de escolha não jogou.
		if jogador.Character and cofres[jogador] then
			somarRodada(jogador, true)
			task.spawn(salvar, jogador, cofres[jogador])
		end
	end
end

function Progresso.iniciar()
	local ok, loja = abrirLoja()
	if ok then
		ambiente = {
			loja = loja,
			esperar = function(segundos)
				task.wait(segundos)
			end,
			sortear = math.random,
			novoId = function()
				return HttpService:GenerateGUID(false)
			end,
		}
	else
		warn(`[Progresso] nada será salvo: {loja}`)
	end

	Players.PlayerAdded:Connect(aoEntrar)
	Players.PlayerRemoving:Connect(aoSair)
	for _, jogador in Players:GetPlayers() do
		task.spawn(aoEntrar, jogador)
	end

	game:BindToClose(function()
		for jogador in table.clone(cofres) do
			task.spawn(aoSair, jogador)
		end
		local limite = os.clock() + ESPERA_AO_FECHAR
		while salvamentos > 0 and os.clock() < limite do
			task.wait(0.1)
		end
	end)
end

return Progresso
