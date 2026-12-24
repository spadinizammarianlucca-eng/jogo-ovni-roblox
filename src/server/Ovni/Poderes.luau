--!strict
-- Faz o laser e a bomba acontecerem (M03). Só o servidor decide o que foi acertado.
-- O cliente recebe avisos pelo RemoteEvent EfeitoPoder e só desenha (ver Shared/Efeitos).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Classes = require(ReplicatedStorage.Shared.Config.Classes)
local Equipes = require(script.Parent.Equipes)
local Mira = require(script.Parent.Mira)
local Regras = require(ReplicatedStorage.Shared.Classes.Regras)
local Tiros = require(script.Parent.Tiros)
local Trajetoria = require(ReplicatedStorage.Shared.Poderes.Trajetoria)

local TAG_ALVO = "AlvoCidade"

type Projetil = {
	id: number,
	jogador: Player,
	poder: any,
	pos: Trajetoria.Vetor,
	-- Laser: direção (tamanho 1). Bomba: velocidade.
	movimento: Trajetoria.Vetor,
	alvo: Trajetoria.Vetor?,
	predioAlvo: BasePart?,
	idade: number,
}

local Poderes = {}

local function tabela(v: Vector3): Trajetoria.Vetor
	return { x = v.X, y = v.Y, z = v.Z }
end

local function vetor(v: Trajetoria.Vetor): Vector3
	return Vector3.new(v.x, v.y, v.z)
end

function Poderes.iniciar(cidade: Instance, acertar: Tiros.Acertar)
	local efeito = Instance.new("RemoteEvent")
	efeito.Name = "EfeitoPoder"
	efeito.Parent = ReplicatedStorage

	local soCidade = RaycastParams.new()
	soCidade.FilterType = Enum.RaycastFilterType.Include
	soCidade.FilterDescendantsInstances = { cidade }

	local areaDaBomba = OverlapParams.new()
	areaDaBomba.FilterType = Enum.RaycastFilterType.Include
	areaDaBomba.FilterDescendantsInstances = { cidade }

	local projeteis: { [number]: Projetil } = {}
	local proximoId = 0
	-- Quantos usos de cada OVNI já viraram laser ou bomba.
	local usosFeitos: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any

	local function aoAcertar(projetil: Projetil, ponto: Vector3, tocados: { BasePart })
		-- A União da Terra não estraga a cidade: a explosão aparece, mas nada pisca nem perde vida.
		local alvos = if Equipes.atacaCidade(projetil.jogador) then tocados else {}
		efeito:FireAllClients("Impacto", {
			id = projetil.id,
			tipo = projetil.poder.tipo,
			ponto = ponto,
			raio = projetil.poder.raio,
			alvos = alvos,
		})
		if #alvos > 0 then
			acertar(projetil.jogador, alvos, projetil.poder.dano, ponto)
		end
	end

	local function disparar(jogador: Player, raiz: BasePart, poder: any)
		local pos = raiz.Position - Vector3.yAxis * 3
		local movimento: Vector3
		local alvo: Vector3? = nil
		local predioAlvo: BasePart? = nil

		if poder.tipo == "Laser" then
			movimento = Mira.direcao(jogador, raiz, soCidade)
			local pontos, partes = {}, {}
			for _, parte in if Equipes.atacaCidade(jogador) then CollectionService:GetTagged(TAG_ALVO) else {} do
				if parte:IsA("BasePart") then
					-- Mira na altura do OVNI, sem passar do topo nem da base do prédio.
					local meio = parte.Size.Y / 2 - 2
					local y = math.clamp(pos.Y, parte.Position.Y - meio, parte.Position.Y + meio)
					table.insert(pontos, { x = parte.Position.X, y = y, z = parte.Position.Z })
					table.insert(partes, parte)
				end
			end
			local n = Trajetoria.escolherAlvo(tabela(pos), tabela(movimento), pontos, poder.alcance, poder.cone)
			alvo = n and vetor(pontos[n])
			predioAlvo = n and partes[n]
		else
			movimento = raiz.AssemblyLinearVelocity
		end

		proximoId += 1
		projeteis[proximoId] = {
			id = proximoId,
			jogador = jogador,
			poder = poder,
			pos = tabela(pos),
			movimento = tabela(movimento),
			alvo = alvo and tabela(alvo),
			predioAlvo = predioAlvo,
			idade = 0,
		}
		efeito:FireAllClients("Disparo", {
			id = proximoId,
			classe = raiz:GetAttribute("Classe"),
			pos = pos,
			movimento = movimento,
			alvo = alvo,
		})
	end

	local function mover(projetil: Projetil, dt: number)
		local poder = projetil.poder
		local antes = vetor(projetil.pos)
		if poder.tipo == "Laser" then
			-- Se outro tiro derrubou o alvo antes, o laser segue reto.
			if projetil.predioAlvo and not CollectionService:HasTag(projetil.predioAlvo, TAG_ALVO) then
				projetil.alvo = nil
			end
			projetil.pos, projetil.movimento = Trajetoria.passoLaser(
				projetil.pos,
				projetil.movimento,
				projetil.alvo,
				poder.velocidade,
				projetil.idade,
				dt
			)
		else
			projetil.pos, projetil.movimento =
				Trajetoria.passoBomba(projetil.pos, projetil.movimento, poder.gravidade, dt)
		end
		projetil.idade += dt

		local batida = workspace:Raycast(antes, vetor(projetil.pos) - antes, soCidade)
		if batida then
			projeteis[projetil.id] = nil
			local alvos = {}
			if poder.tipo == "Bomba" then
				for _, parte in workspace:GetPartBoundsInRadius(batida.Position, poder.raio, areaDaBomba) do
					if CollectionService:HasTag(parte, TAG_ALVO) then
						table.insert(alvos, parte)
					end
				end
			elseif CollectionService:HasTag(batida.Instance, TAG_ALVO) then
				table.insert(alvos, batida.Instance)
			end
			aoAcertar(projetil, batida.Position, alvos)
		elseif projetil.idade >= poder.tempoMax then
			projeteis[projetil.id] = nil
			aoAcertar(projetil, vetor(projetil.pos), {})
		end
	end

	RunService.PostSimulation:Connect(function(dt)
		for _, projetil in table.clone(projeteis) do
			mover(projetil, dt)
		end
		for _, jogador in Players:GetPlayers() do
			local personagem = jogador.Character
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not raiz then
				continue
			end
			local usos = (raiz:GetAttribute("PoderUsos") or 0) :: number
			if usos > (usosFeitos[raiz] or 0) then
				usosFeitos[raiz] = usos
				local classe = Regras.porId(Classes, raiz:GetAttribute("Classe"))
				-- A invisibilidade não tem projétil: ela é só o atributo PoderAte.
				if classe and classe.poder.tipo ~= "Invisivel" then
					disparar(jogador, raiz, classe.poder)
				end
			end
		end
	end)
end

return Poderes
