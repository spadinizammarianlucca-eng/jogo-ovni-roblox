--!strict
-- Botão do poder (M03): decide quando ele sai e conta a recarga. Roda na simulação (D-003).
-- O que o poder faz (laser, bomba) acontece no servidor, em Server.Ovni.Poderes.
--
-- Atributos do HumanoidRootPart:
--   Classe         id da classe, posto pelo servidor quando o OVNI nasce
--   PoderApertado  se a tecla estava apertada no passo anterior
--   PoderProntoEm  quando pode usar de novo, em time()
--   PoderAte       até quando fica invisível, em time()
--   PoderUsos      quantas vezes usou

local Shared = script.Parent.Parent

local Classes = require(Shared.Config.Classes)
local Regras = require(Shared.Classes.Regras)

local Poder = {}

Poder.Acoes = {
	{
		nome = "UsarPoder",
		tipo = Enum.InputActionType.Bool,
		teclas = {
			Teclado = { KeyCode = Enum.KeyCode.Q },
			Controle = { KeyCode = Enum.KeyCode.ButtonX },
		},
	},
}

function Poder.simularJogador(_jogador: Player, raiz: BasePart, controles: Instance, _dt: number)
	local acao = controles:FindFirstChild("UsarPoder") :: InputAction?
	local classe = Regras.porId(Classes, raiz:GetAttribute("Classe"))
	if not acao or not classe then
		return
	end

	local agora = time()
	local apertado = acao:GetState() == true
	local estavaApertado = raiz:GetAttribute("PoderApertado") == true
	local prontoEm = (raiz:GetAttribute("PoderProntoEm") or 0) :: number
	local ate = (raiz:GetAttribute("PoderAte") or 0) :: number
	local usos = (raiz:GetAttribute("PoderUsos") or 0) :: number

	if Regras.podeUsar(apertado, estavaApertado, agora, prontoEm) then
		prontoEm = agora + classe.poder.recarga
		usos += 1
		if classe.poder.tipo == "Invisivel" then
			ate = agora + classe.poder.duracao
		end
	end

	raiz:SetAttribute("PoderApertado", apertado)
	raiz:SetAttribute("PoderProntoEm", prontoEm)
	raiz:SetAttribute("PoderAte", ate)
	raiz:SetAttribute("PoderUsos", usos)
end

return Poder
