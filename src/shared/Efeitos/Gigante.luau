--!strict
-- O que os cargueiros (M23, M27) e as naves-mãe (M24) têm em comum: um OVNI enorme e a placa que diz onde ele está.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Estilo = require(script.Parent.Parent.Interface.Estilo)
local Pecas = require(script.Parent.Pecas)

-- lugar e tamanho já na escala grande.
export type Peca = { parte: BasePart, tamanho: Vector3, lugar: CFrame }

local Gigante = {}

-- Uma cópia grande de um modelo, em peças soltas. nil se ele ainda não carregou.
function Gigante.montar(id: string, escala: number): { Peca }?
	local modelos = ReplicatedStorage:FindFirstChild("Ovnis")
	local modelo = modelos and modelos:FindFirstChild(id)
	if not modelo then
		return nil
	end
	local pecas: { Peca } = {}
	for _, original in modelo:GetChildren() do
		if original:IsA("BasePart") then
			local lugar = original.CFrame
			local parte = original:Clone()
			local tamanho = original.Size * escala
			parte.Size = tamanho
			Pecas.soVisual(parte)
			table.insert(pecas, { parte = parte, tamanho = tamanho, lugar = lugar.Rotation + lugar.Position * escala })
		end
	end
	return pecas
end

-- Uma placa que diz onde ele está, mesmo quando o jogador olha para o outro lado.
-- desce: quanto fica mais para baixo na borda da tela, para duas placas não ficarem uma em cima da outra.
function Gigante.placa(nome: string, cor: Color3, desce: number?)
	local borda = desce or 0
	local tela = Instance.new("ScreenGui")
	tela.Name = nome
	tela.ResetOnSpawn = false
	tela.IgnoreGuiInset = true
	tela.DisplayOrder = -1
	tela.Enabled = false
	local texto = Estilo.texto("Placa", "", 20)
	texto.AnchorPoint = Vector2.new(0.5, 0.5)
	texto.Size = UDim2.fromOffset(240, 26)
	texto.TextColor3 = cor
	texto.TextStrokeTransparency = 0.3
	texto.Parent = tela
	tela.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local placa = { tela = tela }

	function placa.esconder()
		tela.Enabled = false
	end

	function placa.mostrar(titulo: string, ponto: Vector3, novaCor: Color3?)
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		tela.Enabled = true
		texto.TextColor3 = novaCor or cor
		local tamanho = camera.ViewportSize
		local lugar, naTela = camera:WorldToViewportPoint(ponto)
		if naTela and lugar.Y > 270 then
			texto.Text = `▼ {titulo}`
			texto.Position = UDim2.fromOffset(lugar.X, lugar.Y)
			return
		end
		-- Fora da tela: fica na borda, do lado para onde é preciso virar.
		local relativo = camera.CFrame:PointToObjectSpace(ponto)
		if naTela or (relativo.Z < 0 and math.abs(relativo.X) < -relativo.Z * 0.6) then
			texto.Text = `▲ {titulo}`
			texto.Position = UDim2.fromOffset(math.clamp(lugar.X, 130, tamanho.X - 130), 270 + borda)
		else
			local direita = relativo.X > 0
			texto.Text = if direita then `{titulo} ▶` else `◀ {titulo}`
			texto.Position = UDim2.fromOffset(if direita then tamanho.X - 130 else 130, tamanho.Y * 0.4 + borda)
		end
	end

	return placa
end

return Gigante
