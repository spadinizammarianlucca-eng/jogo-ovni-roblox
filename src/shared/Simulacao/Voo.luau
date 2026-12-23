--!strict
-- Voo do OVNI (M02): lê os controles e muda a velocidade. As contas ficam em Shared.Voo.Fisica.

local Shared = script.Parent.Parent

local Classes = require(Shared.Config.Classes)
local ConfigCidade = require(Shared.Config.Cidade)
local ConfigVoo = require(Shared.Config.Voo)
local Fisica = require(Shared.Voo.Fisica)
local Layout = require(Shared.Cidade.Layout)
local Regras = require(Shared.Classes.Regras)

assert(Fisica.validarConfig(ConfigVoo))
assert(Regras.validar(Classes))

-- Calculado da configuração: dá o mesmo resultado no servidor e no cliente.
local LIMITES = Fisica.limitesDoVoo(ConfigVoo, Layout.gerar(ConfigCidade).limites)

local VOO_DA_CLASSE: { [string]: any } = {}
for _, classe in Classes do
	VOO_DA_CLASSE[classe.id] = Regras.configDoVoo(ConfigVoo, classe)
end

local Voo = {}

Voo.Acoes = {
	{
		nome = "VooDirecao",
		tipo = Enum.InputActionType.Direction2D,
		teclas = {
			Teclado = {
				Up = Enum.KeyCode.W,
				Down = Enum.KeyCode.S,
				Left = Enum.KeyCode.A,
				Right = Enum.KeyCode.D,
			},
			Controle = { KeyCode = Enum.KeyCode.Thumbstick1 },
		},
	},
	{
		nome = "VooAltura",
		tipo = Enum.InputActionType.Direction1D,
		teclas = {
			Teclado = { Up = Enum.KeyCode.Space, Down = Enum.KeyCode.LeftShift },
			Controle = { Up = Enum.KeyCode.ButtonR2, Down = Enum.KeyCode.ButtonL2 },
		},
	},
}

function Voo.simularJogador(jogador: Player, raiz: BasePart, controles: Instance, dt: number)
	local acaoDirecao = controles:FindFirstChild("VooDirecao") :: InputAction?
	local acaoAltura = controles:FindFirstChild("VooAltura") :: InputAction?
	local config = VOO_DA_CLASSE[raiz:GetAttribute("Classe") :: any]
	if not acaoDirecao or not acaoAltura or not config then
		return
	end

	local direcao = acaoDirecao:GetState() :: Vector2
	local olhar = jogador:GetCameraState().CFrame.LookVector
	local x, z = Fisica.direcaoNoMapa(olhar.X, olhar.Z, direcao.X, direcao.Y)
	local y = Fisica.sanear(acaoAltura:GetState())

	local vel = raiz.AssemblyLinearVelocity
	local pos = raiz.Position
	local nova = Fisica.passo(
		config,
		{ x = vel.X, y = vel.Y, z = vel.Z },
		{ x = pos.X, y = pos.Y, z = pos.Z },
		{ x = x, y = y, z = z },
		LIMITES,
		dt
	)
	raiz.AssemblyLinearVelocity = Vector3.new(nova.x, nova.y, nova.z)

	-- Vira a frente do OVNI para onde a câmera olha. Olhando reto para cima ou para baixo, fica como está.
	local reto = raiz:FindFirstChild("Reto") :: AlignOrientation?
	if reto and olhar.X * olhar.X + olhar.Z * olhar.Z > 1e-4 then
		local frente = raiz.CFrame.LookVector
		local angulo =
			Fisica.virar(math.atan2(-frente.X, -frente.Z), math.atan2(-olhar.X, -olhar.Z), config.giro, dt)
		reto.CFrame = CFrame.Angles(0, angulo, 0)
	end
end

return Voo
