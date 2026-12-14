class_name TelaCreditos
extends "res://scripts/ui/tela_menu.gd"

@export_multiline var texto_creditos: String = """DESENVOLVIMENTO DO JOGO
Maria Vitória P. de S. Sangaleti
Juliano R. Sangaleti

SPRITES
Maria Vitória P. de S. Sangaleti

MÚSICA
Juliano R. Sangaleti

Trabalho da disciplina de Desenvolvimento de Jogos, Universidade Tecnológica Federal do Paraná — Campus Campo Mourão.
Professor: Marcos Silvano Almeida.

ENGINE
Godot Engine"""

var sobreposta: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	tocar_musica_menu = not sobreposta
	super._ready()

	if sobreposta:
		$Fundo.hide()
		$Sombra.color = Color(0.04, 0.01, 0.05, 0.96)
		$Centro.anchor_left = 0.0

	(conteudo.get_node("Titulo") as Label).text = "CRÉDITOS"

	var rolagem := conteudo.get_node("Rolagem") as ScrollContainer
	rolagem.custom_minimum_size = Vector2(450.0, 300.0)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var texto := rolagem.get_node("Texto") as Label
	texto.text = texto_creditos
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	texto.add_theme_font_size_override("font_size", 18)

	var voltar := conteudo.get_node("Voltar") as Button
	voltar.text = "Voltar"
	voltar.pressed.connect(_voltar)
	voltar.grab_focus()


func _voltar() -> void:
	if sobreposta:
		queue_free()
	else:
		trocar_tela(MENU)


func _input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") and not evento.is_echo():
		get_viewport().set_input_as_handled()
		_voltar()
