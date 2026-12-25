--!strict
-- Faz cada jogador nascer com o OVNI que escolheu, num dos pontos do céu, e renascer se for destruído.
-- O nascimento automático está desligado no projeto: ninguém aparece antes de a cidade existir
-- e de escolher uma classe (M03).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Classes = require(ReplicatedStorage.Shared.Config.Classes)
local ConfigCargueiro = require(ReplicatedStorage.Shared.Config.Cargueiro)
local ConfigDefesa = require(ReplicatedStorage.Shared.Config.Defesa)
local ConfigEquipes = require(ReplicatedStorage.Shared.Config.Equipes)
local ConfigNavesMae = require(ReplicatedStorage.Shared.Config.NavesMae)
local Equipes = require(script.Parent.Equipes)
local Modelo = require(script.Parent.Modelo)
local Progresso = require(script.Parent.Parent.Progresso)
local Regras = require(ReplicatedStorage.Shared.Classes.Regras)
local Tecnologia = require(script.Parent.Parent.Batalha.Tecnologia)
local Vida = require(script.Parent.Vida)

-- Espera mínima entre dois pedidos (reiniciar ou trocar de OVNI) do mesmo jogador, em segundos.
local ESPERA_PEDIDO = 2

local Entrada = {}

local function novoPedido(nome: string): RemoteEvent
	local pedido = Instance.new("RemoteEvent")
	pedido.Name = nome
	pedido.Parent = ReplicatedStorage
	return pedido
end

-- Devolve uma função que faz todo mundo que está jogando nascer de novo (usada entre as rodadas).
-- pontos: onde cada equipe nasce.
function Entrada.iniciar(pontos: { [string]: { Vector3 } }): () -> ()
	Equipes.iniciar()
	Modelo.criar().Parent = StarterPlayer
	Modelo.carregarTodos(Classes)
	Modelo.carregarTodos(ConfigNavesMae.modelos)
	Modelo.carregarTodos(ConfigCargueiro.modelos)

	-- O Roblox põe em todo personagem um script chamado Health, que recupera vida sozinho.
	-- Um script vazio com o mesmo nome fica no lugar dele: quem cuida da vida é o módulo Vida.
	local semRecuperar = Instance.new("Script")
	semRecuperar.Name = "Health"
	semRecuperar.Parent = StarterPlayer:WaitForChild("StarterCharacterScripts")
	Vida.iniciar()

	-- O cliente só pede; quem faz é o servidor (ver Shared/Interface).
	local pedirReinicio = novoPedido("PedirReinicio")
	local escolherClasse = novoPedido("EscolherClasse")

	local proximo = 0
	local ultimoPedido: { [Player]: number } = {}
	local classeDe: { [Player]: any } = {}
	-- A recarga do poder continua no OVNI novo: reiniciar não pode servir para recarregar.
	local prontoEm: { [Player]: number } = {}
	local nascer: (jogador: Player, inteiro: boolean) -> ()

	local function aoNascer(jogador: Player, personagem: Model)
		local classe = classeDe[jogador]
		local raiz = personagem:WaitForChild("HumanoidRootPart") :: BasePart
		local humanoide = personagem:WaitForChild("Humanoid") :: Humanoid

		Equipes.entrar(jogador, classe)
		Modelo.vestir(personagem, classe)
		Vida.aoNascer(jogador, personagem, humanoide, Tecnologia.vidaMax(classe))
		raiz:SetAttribute("PoderProntoEm", prontoEm[jogador] or 0)
		raiz:SetAttribute("Classe", classe.id)

		proximo += 1
		local daEquipe = pontos[Regras.equipeDe(ConfigEquipes, classe).id]
		local ponto = daEquipe[proximo % #daEquipe + 1]
		-- Nasce virado para o centro da cidade.
		personagem:PivotTo(CFrame.lookAt(ponto, Vector3.new(0, ponto.Y, 0)))

		-- O evento Died não dispara com EvaluateStateMachine desligado, então olhamos a vida.
		local destruido = false
		humanoide.HealthChanged:Connect(function(vida)
			if vida > 0 or destruido then
				return
			end
			destruido = true
			Vida.explodir(personagem)
			jogador:SetAttribute("VoltaEm", workspace:GetServerTimeNow() + ConfigDefesa.tempoRenascer)
			task.wait(ConfigDefesa.tempoRenascer)
			if jogador.Parent and jogador.Character == personagem then
				nascer(jogador, true)
			end
		end)
	end

	function nascer(jogador: Player, inteiro: boolean)
		if not classeDe[jogador] then
			return
		end
		local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
		if raiz then
			prontoEm[jogador] = (raiz:GetAttribute("PoderProntoEm") or 0) :: number
		end
		Vida.guardar(jogador, inteiro)
		local ok, erro = pcall(jogador.LoadCharacterAsync, jogador)
		if not ok and jogador.Parent then
			warn(`[OVNI] não consegui criar o OVNI de {jogador.Name}: {erro}`)
		end
	end

	local function podePedir(jogador: Player): boolean
		local agora = os.clock()
		if agora - (ultimoPedido[jogador] or -math.huge) < ESPERA_PEDIDO then
			return false
		end
		ultimoPedido[jogador] = agora
		return true
	end

	pedirReinicio.OnServerEvent:Connect(function(jogador)
		if classeDe[jogador] and not Vida.destruido(jogador) and podePedir(jogador) then
			nascer(jogador, false)
		end
	end)
	escolherClasse.OnServerEvent:Connect(function(jogador, id)
		local classe = Regras.porId(Classes, id)
		if classe and podePedir(jogador) then
			classeDe[jogador] = classe
			Progresso.escolheu(jogador, classe.id)
			-- Destruído, ele já volta com a classe nova quando a espera acabar.
			if not Vida.destruido(jogador) then
				nascer(jogador, false)
			end
		end
	end)

	-- Sem personagem, o Roblox não envia a cidade. Este ponto no centro faz ela aparecer na tela de escolha.
	local mirante = Instance.new("Part")
	mirante.Name = "Mirante"
	mirante.Anchored = true
	mirante.Transparency = 1
	mirante.CanCollide = false
	mirante.CanTouch = false
	mirante.CanQuery = false
	mirante.Position = Vector3.new(0, 60, 0)
	mirante.Parent = workspace

	local function aoEntrar(jogador: Player)
		jogador.ReplicationFocus = mirante
		jogador.CharacterAdded:Connect(function(personagem)
			jogador.ReplicationFocus = nil
			aoNascer(jogador, personagem)
		end)
	end
	Players.PlayerAdded:Connect(aoEntrar)
	for _, jogador in Players:GetPlayers() do
		aoEntrar(jogador)
	end
	Players.PlayerRemoving:Connect(function(jogador)
		ultimoPedido[jogador] = nil
		classeDe[jogador] = nil
		prontoEm[jogador] = nil
	end)

	return function()
		for _, jogador in Players:GetPlayers() do
			if jogador.Character then
				task.spawn(nascer, jogador, true)
			end
		end
	end
end

return Entrada
