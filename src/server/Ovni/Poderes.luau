--!strict
-- Faz o laser e a bomba acontecerem (M03, M21). Só o servidor decide o que foi acertado.
-- O cliente recebe avisos pelo RemoteEvent EfeitoPoder e só desenha (ver Shared/Efeitos).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Combate = require(script.Parent.Parent.Batalha.Combate)
local ConfigBatalha = require(ReplicatedStorage.Shared.Config.Batalha)
local Mira = require(script.Parent.Mira)
local Naves = require(script.Parent.Parent.Batalha.Naves)
local RegrasBatalha = require(ReplicatedStorage.Shared.Batalha.Regras)
local Tiros = require(script.Parent.Tiros)
local Trajetoria = require(ReplicatedStorage.Shared.Poderes.Trajetoria)

local TAG_ALVO = "AlvoCidade"

type Projetil = {
	id: number,
	autor: Naves.Autor,
	poder: any,
	pos: Trajetoria.Vetor,
	-- Laser: direção (tamanho 1). Bomba: velocidade.
	movimento: Trajetoria.Vetor,
	alvo: Trajetoria.Vetor?,
	predioAlvo: BasePart?,
	naveAlvo: Naves.Nave?,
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

	local function aoAcertar(projetil: Projetil, ponto: Vector3, tocados: { BasePart }, naves: { Naves.Nave })
		-- A União da Terra não estraga a cidade: a explosão aparece, mas nada pisca nem perde vida.
		local alvos = if projetil.autor.equipe.atacaCidade then tocados else {}
		efeito:FireAllClients("Impacto", {
			id = projetil.id,
			tipo = projetil.poder.tipo,
			ponto = ponto,
			raio = projetil.poder.raio,
			alvos = alvos,
		})
		if #alvos > 0 then
			acertar(projetil.autor, alvos, projetil.poder.dano * Combate.forca(projetil.autor, false), ponto)
		end
		for _, nave in naves do
			local bruto = projetil.poder.dano * Combate.forca(projetil.autor, true)
			local dano = RegrasBatalha.danoDoPoder(ConfigBatalha, bruto, nave.humanoide.MaxHealth)
			Combate.ferir(nave, dano, projetil.autor, ponto)
		end
	end

	local function disparar(nave: Naves.Nave)
		local raiz, poder = nave.raiz, nave.classe.poder
		local pos = raiz.Position - Vector3.yAxis * 3
		local movimento: Vector3
		local alvo: Vector3? = nil
		local predioAlvo: BasePart? = nil
		local naveAlvo: Naves.Nave? = nil

		if poder.tipo == "Laser" then
			local inimigas = Naves.inimigas(nave.equipe)
			movimento = Mira.direcao(nave, inimigas, soCidade)
			local pontos: { Trajetoria.Vetor }, donos: { any } = {}, {}
			for _, inimiga in inimigas do
				if Naves.visivel(inimiga) then
					table.insert(pontos, tabela(inimiga.raiz.Position))
					table.insert(donos, inimiga)
				end
			end
			for _, parte in if nave.equipe.atacaCidade then CollectionService:GetTagged(TAG_ALVO) else {} do
				if parte:IsA("BasePart") then
					-- Mira na altura do OVNI, sem passar do topo nem da base do prédio.
					local meio = parte.Size.Y / 2 - 2
					local y = math.clamp(pos.Y, parte.Position.Y - meio, parte.Position.Y + meio)
					table.insert(pontos, { x = parte.Position.X, y = y, z = parte.Position.Z })
					table.insert(donos, parte)
				end
			end
			local n = Trajetoria.escolherAlvo(tabela(pos), tabela(movimento), pontos, poder.alcance, poder.cone)
			alvo = n and vetor(pontos[n])
			local dono = n and donos[n]
			if typeof(dono) == "Instance" then
				predioAlvo = dono :: BasePart
			else
				naveAlvo = dono
			end
		else
			movimento = raiz.AssemblyLinearVelocity
		end

		proximoId += 1
		projeteis[proximoId] = {
			id = proximoId,
			autor = { equipe = nave.equipe, jogador = nave.jogador },
			poder = poder,
			pos = tabela(pos),
			movimento = tabela(movimento),
			alvo = alvo and tabela(alvo),
			predioAlvo = predioAlvo,
			naveAlvo = naveAlvo,
			idade = 0,
		}
		efeito:FireAllClients("Disparo", {
			id = proximoId,
			classe = raiz:GetAttribute("Classe"),
			pos = pos,
			movimento = movimento,
			alvo = alvo,
			nave = naveAlvo and naveAlvo.raiz,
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
			-- Uma nave se mexe: o laser vai atrás, até ela explodir ou ficar invisível.
			local naveAlvo = projetil.naveAlvo
			if naveAlvo then
				local segue = naveAlvo.raiz.Parent and naveAlvo.humanoide.Health > 0 and Naves.visivel(naveAlvo)
				projetil.alvo = if segue then tabela(naveAlvo.raiz.Position) else nil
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

		local caminho = vetor(projetil.pos) - antes
		local batida = workspace:Raycast(antes, caminho, soCidade)
		local fim = if batida then batida.Position else antes + caminho
		local inimigas = Naves.inimigas(projetil.autor.equipe)
		local tocada, ponto = Combate.noCaminho(inimigas, antes, fim - antes)
		if batida or tocada then
			local centro = if tocada then ponto else fim
			projeteis[projetil.id] = nil
			local alvos, naves = {}, {}
			if poder.tipo == "Bomba" then
				for _, parte in workspace:GetPartBoundsInRadius(centro, poder.raio, areaDaBomba) do
					if CollectionService:HasTag(parte, TAG_ALVO) then
						table.insert(alvos, parte)
					end
				end
				for _, nave in inimigas do
					if nave == tocada or (nave.raiz.Position - centro).Magnitude <= poder.raio then
						table.insert(naves, nave)
					end
				end
			elseif tocada then
				table.insert(naves, tocada)
			elseif batida and CollectionService:HasTag(batida.Instance, TAG_ALVO) then
				table.insert(alvos, batida.Instance)
			end
			aoAcertar(projetil, centro, alvos, naves)
		elseif projetil.idade >= poder.tempoMax then
			projeteis[projetil.id] = nil
			aoAcertar(projetil, vetor(projetil.pos), {}, {})
		end
	end

	RunService.PostSimulation:Connect(function(dt)
		for _, projetil in table.clone(projeteis) do
			mover(projetil, dt)
		end
		for _, nave in Naves.vivas() do
			local raiz = nave.raiz
			local usos = (raiz:GetAttribute("PoderUsos") or 0) :: number
			if usos > (usosFeitos[raiz] or 0) then
				usosFeitos[raiz] = usos
				-- A invisibilidade não tem projétil: ela é só o atributo PoderAte.
				if nave.classe.poder.tipo ~= "Invisivel" then
					disparar(nave)
				end
			end
		end
	end)
end

return Poderes
