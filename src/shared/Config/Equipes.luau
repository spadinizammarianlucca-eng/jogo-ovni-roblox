-- As duas equipes da guerra (M20, D-004). Uma classe sem "equipe" em Config/Classes é dos Invasores.
-- atacaCidade: os tiros dela estragam os prédios e as torres. As torres só atiram em quem ataca a cidade.
-- vitrine: a classe que aparece no cartão da equipe.

return {
	{
		id = "Invasores",
		nome = "Invasores",
		descricao = "Naves alienígenas que vieram tomar a cidade.",
		missao = "Destrua os prédios para ganhar pontos e fuja dos tiros das torres.",
		cor = { 255, 110, 40 },
		corDoTime = "Bright orange",
		vitrine = "NaveMae",
		titulo = "Escolha o seu OVNI",
		trocar = "Trocar OVNI",
		atacaCidade = true,
	},
	{
		id = "Terra",
		nome = "União da Terra",
		descricao = "Pilotos humanos que defendem a cidade.",
		missao = "As torres estão do seu lado. A batalha contra os Invasores chega em breve.",
		cor = { 70, 170, 255 },
		corDoTime = "Bright blue",
		vitrine = "Comandante",
		titulo = "Escolha a sua nave",
		trocar = "Trocar nave",
		atacaCidade = false,
	},
}
