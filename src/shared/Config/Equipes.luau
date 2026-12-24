-- As duas equipes da guerra (M20, D-004). Uma classe sem "equipe" em Config/Classes é dos Invasores.
-- atacaCidade: os tiros dela estragam os prédios e as torres. As torres só atiram em quem ataca a cidade.
-- capturaPedacos: pega os pedaços das naves inimigas e ganha tecnologia (M22).
-- vitrine: a classe que aparece no cartão da equipe.

return {
	{
		id = "Invasores",
		nome = "Invasores",
		descricao = "Naves alienígenas que vieram tomar a cidade.",
		missao = "Destrua a cidade, derrube as naves da Terra e fuja das torres.",
		cor = { 255, 110, 40 },
		corDoTime = "Bright orange",
		vitrine = "NaveMae",
		venceu = "Os Invasores venceram!",
		titulo = "Escolha o seu OVNI",
		trocar = "Trocar OVNI",
		atacaCidade = true,
		capturaPedacos = false,
	},
	{
		id = "Terra",
		nome = "União da Terra",
		descricao = "Pilotos humanos que defendem a cidade.",
		missao = "Derrube os invasores e pegue os pedaços deles para ficar mais forte.",
		cor = { 70, 170, 255 },
		corDoTime = "Bright blue",
		vitrine = "Comandante",
		venceu = "A União da Terra venceu!",
		titulo = "Escolha a sua nave",
		trocar = "Trocar nave",
		atacaCidade = false,
		capturaPedacos = true,
	},
}
