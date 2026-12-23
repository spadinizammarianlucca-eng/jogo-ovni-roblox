-- Configuração do voo do OVNI (M02). Para mudar a sensação do voo, mexa só aqui.

return {
	-- Velocidade máxima, em studs por segundo.
	velocidadeMax = 80, -- para os lados, para a frente e para trás
	velocidadeVerticalMax = 45, -- para subir e descer

	-- Quanto a velocidade muda por segundo com uma tecla apertada. Maior = responde mais rápido.
	aceleracao = 90,

	-- Embalo: quanto o OVNI freia sozinho depois de soltar as teclas.
	-- Menor = desliza mais longe; maior = para mais rápido.
	freio = 1.4,

	-- Abaixo desta velocidade, sem tecla apertada, ele para de vez.
	velocidadeParado = 0.5,

	-- Quanto ele gira por segundo para olhar para a mira, em radianos (6,28 = uma volta inteira).
	giro = 7,

	-- Distância mínima entre o centro do OVNI e a borda do mapa ou o teto.
	margem = 8,
	-- Altura mínima do centro do OVNI.
	alturaMin = 5,
}
