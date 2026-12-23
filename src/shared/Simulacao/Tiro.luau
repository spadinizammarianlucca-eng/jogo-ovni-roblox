--!strict
-- Tiro normal (M04): conta os tiros enquanto o botão está apertado. Roda na simulação (D-003).
-- Onde o tiro acerta é decidido no servidor, em Server.Ovni.Tiros.
--
-- Atributos do HumanoidRootPart:
--   TiroProntoEm  quando pode atirar de novo, em time()
--   Tiros         quantos tiros já deu

local Shared = script.Parent.Parent

local ConfigInvasao = require(Shared.Config.Invasao)
local RegrasInvasao = require(Shared.Invasao.Regras)

assert(RegrasInvasao.validar(ConfigInvasao))

local INTERVALO = 1 / ConfigInvasao.tirosPorSegundo
-- time() anda em passos de 1/60; a folga evita perder um passo por arredondamento.
local FOLGA = 0.001

local Tiro = {}

Tiro.Acoes = {
	{
		nome = "Atirar",
		tipo = Enum.InputActionType.Bool,
		teclas = {
			Mouse = { KeyCode = Enum.KeyCode.MouseLeftButton },
			Controle = { KeyCode = Enum.KeyCode.ButtonR1 },
		},
	},
}

function Tiro.simularJogador(_jogador: Player, raiz: BasePart, controles: Instance, _dt: number)
	local acao = controles:FindFirstChild("Atirar") :: InputAction?
	if not acao or not raiz:GetAttribute("Classe") or acao:GetState() ~= true then
		return
	end
	local agora = time()
	if agora + FOLGA >= ((raiz:GetAttribute("TiroProntoEm") or 0) :: number) then
		raiz:SetAttribute("TiroProntoEm", agora + INTERVALO)
		raiz:SetAttribute("Tiros", ((raiz:GetAttribute("Tiros") or 0) :: number) + 1)
	end
end

return Tiro
