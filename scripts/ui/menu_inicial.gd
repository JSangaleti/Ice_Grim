extends "res://scripts/ui/tela_menu.gd"


func _ready() -> void:
	super._ready()

	(conteudo.get_node("Titulo") as Label).text = "ICE GRIM"

	var jogar := conteudo.get_node("Jogar") as Button
	var opcoes := conteudo.get_node("Opcoes") as Button
	var creditos := conteudo.get_node("Creditos") as Button
	var sair := conteudo.get_node("Sair") as Button

	jogar.text = "Jogar"
	opcoes.text = "Opções"
	creditos.text = "Créditos"
	sair.text = "Sair"

	jogar.pressed.connect(iniciar_partida)
	opcoes.pressed.connect(_abrir_opcoes)
	creditos.pressed.connect(_abrir_creditos)
	configurar_saida(sair)

	jogar.grab_focus()


func _abrir_opcoes() -> void:
	trocar_tela(OPCOES)


func _abrir_creditos() -> void:
	trocar_tela(CREDITOS)
