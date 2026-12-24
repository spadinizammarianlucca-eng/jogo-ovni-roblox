--!strict
-- Pedaços que os invasores soltam quando explodem (M22): aparecem, são pegos e somem. Só no servidor.
-- Cada pedaço é uma parte invisível em workspace.Pedacos; o cliente desenha (ver Shared/Efeitos/Pedacos).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Combate = require(script.Parent.Combate)
local Config = require(ReplicatedStorage.Shared.Config.Tecnologia)
local Naves = require(script.Parent.Naves)
local Tecnologia = require(script.Parent.Tecnologia)

-- roboEm: a partir de quando as naves do computador também podem pegar.
type Pedaco = { parte: Part, someEm: number, roboEm: number }

local Pedacos = {}

local sorte = Random.new()
-- Do mais antigo para o mais novo.
local pedacos: { Pedaco } = {}

local pasta = Instance.new("Folder")
pasta.Name = "Pedacos"
pasta.Parent = workspace

local function tirar(n: number)
	pedacos[n].parte:Destroy()
	table.remove(pedacos, n)
end

function Pedacos.limpar()
	for n = #pedacos, 1, -1 do
		tirar(n)
	end
end

local function soltar(nave: Naves.Nave, soCidade: RaycastParams)
	local centro = nave.raiz.Position
	local giro = sorte:NextNumber(0, 2 * math.pi)
	for n = 1, Config.pedacosPorNave do
		if #pedacos >= Config.maxNoMapa then
			tirar(1)
		end
		local angulo = giro + n / Config.pedacosPorNave * 2 * math.pi
		local desvio = Vector3.new(math.cos(angulo), sorte:NextNumber(-0.3, 0.3), math.sin(angulo)) * Config.espalha
		-- Nunca dentro de um prédio: aí ninguém conseguiria ver.
		if workspace:Raycast(centro, desvio, soCidade) then
			desvio = Vector3.zero
		end
		local parte = Instance.new("Part")
		parte.Name = "Pedaco"
		parte.Size = Vector3.one * 4
		parte.Transparency = 1
		parte.Anchored = true
		parte.CanCollide = false
		parte.CanTouch = false
		parte.CanQuery = false
		parte.CastShadow = false
		parte.Position = centro + desvio
		parte:SetAttribute("Origem", centro)
		parte:SetAttribute("Classe", nave.classe.id)
		parte:SetAttribute("SomeEm", workspace:GetServerTimeNow() + Config.duracao)
		parte.Parent = pasta
		table.insert(pedacos, { parte = parte, someEm = time() + Config.duracao, roboEm = time() + Config.esperaRobo })
	end
end

-- O pedaço mais perto que uma nave do computador consegue buscar, ou nil.
function Pedacos.maisPerto(pos: Vector3, alturaMin: number): BasePart?
	local agora = time()
	local melhor, menor = nil, Config.alcanceRobo
	for _, pedaco in pedacos do
		local distancia = (pedaco.parte.Position - pos).Magnitude
		if agora >= pedaco.roboEm and distancia < menor and pedaco.parte.Position.Y >= alturaMin then
			melhor, menor = pedaco.parte, distancia
		end
	end
	return melhor
end

function Pedacos.iniciar(cidade: Instance)
	local efeito = Instance.new("RemoteEvent")
	efeito.Name = "EfeitoPedaco"
	efeito.Parent = ReplicatedStorage

	local soCidade = RaycastParams.new()
	soCidade.FilterType = Enum.RaycastFilterType.Include
	soCidade.FilterDescendantsInstances = { cidade }

	Combate.aoCair(function(nave)
		-- As navezinhas do cargueiro são pequenas demais para soltar pedaços (M23).
		if not nave.equipe.capturaPedacos and not nave.forca then
			soltar(nave, soCidade)
		end
	end)

	RunService.Heartbeat:Connect(function()
		if #pedacos == 0 then
			return
		end
		local agora = time()
		local vivas = Naves.vivas()
		for n = #pedacos, 1, -1 do
			local pedaco = pedacos[n]
			local ponto = pedaco.parte.Position
			local dono: Naves.Nave? = nil
			for _, nave in vivas do
				local pode = nave.equipe.capturaPedacos and (nave.jogador ~= nil or agora >= pedaco.roboEm)
				if pode and (nave.raiz.Position - ponto).Magnitude <= Config.raioPegar then
					dono = nave
					break
				end
			end
			if dono then
				tirar(n)
				Tecnologia.somar()
				Combate.premiar(dono, Config.pontosPedaco, false)
				efeito:FireAllClients(ponto, dono.jogador, Config.pontosPedaco)
			elseif agora >= pedaco.someEm then
				tirar(n)
			end
		end
	end)
end

return Pedacos
