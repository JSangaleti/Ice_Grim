extends "res://scripts/ui/tela_menu.gd"


func _ready() -> void:
	super._ready()
	GerenciadorPartida.concluir_fase()

	(conteudo.get_node("Titulo") as Label).text = "VOCÊ CONSEGUIU!"
	(conteudo.get_node("Mensagem") as Label).text = \
		"Todas as fases foram concluídas."

	var segundos := int(GerenciadorPartida.tempo_decorrido)
	var minutos := floori(float(segundos) / 60.0)

	(conteudo.get_node("Resumo") as Label).text = (
		"Tentativas na partida: %d\nTempo total da partida: %02d:%02d"
		% [GerenciadorPartida.tentativas, minutos, segundos % 60]
	)

	var jogar := conteudo.get_node("JogarNovamente") as Button
	var menu := conteudo.get_node("MenuInicial") as Button
	var sair := conteudo.get_node("Sair") as Button

	jogar.text = "Jogar novamente"
	menu.text = "Menu inicial"
	sair.text = "Sair"

	jogar.pressed.connect(iniciar_partida)
	menu.pressed.connect(_voltar_menu)
	configurar_saida(sair)

	jogar.grab_focus()


func _voltar_menu() -> void:
	trocar_tela(MENU)
