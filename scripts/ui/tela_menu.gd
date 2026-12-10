extends Control

const MENU := "res://scenes/ui/menu_inicial.tscn"
const OPCOES := "res://scenes/ui/opcoes.tscn"
const PRIMEIRA_FASE := "res://scenes/levels/level_01.tscn"
const CREDITOS := "res://scenes/ui/creditos.tscn"

const MUSICA_MENU: AudioStream = preload(
	"res://assets/music/musica1.mp3"
)
const SOM_BOTAO: AudioStream = preload(
	"res://assets/sfx/ui.mp3"
)
const BACKGROUND: Texture2D = preload(
	"res://assets/images/main_menu_background.png"
)

var tocar_musica_menu: bool = true

@onready var conteudo: VBoxContainer = $Centro/Painel/Margem/Conteudo
@onready var erro_label: Label = $Centro/Painel/Margem/Conteudo/Erro


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var fundo: TextureRect = $Fundo
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.texture = BACKGROUND
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sombra: ColorRect = $Sombra
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sombra.color = Color(0.06, 0.01, 0.08, 0.22)
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Preserva a personagem na metade esquerda do background.
	var centro: CenterContainer = $Centro
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.anchor_left = 0.5

	var painel: PanelContainer = $Centro/Painel
	painel.custom_minimum_size.x = 510.0

	var margem: MarginContainer = $Centro/Painel/Margem
	for lado in ["left", "top", "right", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 24)

	conteudo.add_theme_constant_override("separation", 10)

	var visual := Theme.new()
	visual.default_font_size = 20

	visual.set_color("font_color", "Label", Color("ffe7f3"))
	visual.set_stylebox(
		"panel", "PanelContainer", _caixa("25102de8", "af427a")
	)
	visual.set_stylebox(
		"normal", "Button", _caixa("62224e", "ad487b")
	)
	visual.set_stylebox(
		"hover", "Button", _caixa("8c2e68", "ffc584")
	)
	visual.set_stylebox(
		"pressed", "Button", _caixa("401638", "f48bb4")
	)
	visual.set_stylebox(
		"focus", "Button", _caixa("00000000", "ffd58a")
	)

	theme = visual

	for no in find_children("*", "BaseButton", true, false):
		var botao := no as BaseButton
		botao.custom_minimum_size.y = 44.0
		botao.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		botao.pressed.connect(_som_botao)

	for no in find_children("*", "Label", true, false):
		(no as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var titulo := conteudo.get_node("Titulo") as Label
	titulo.add_theme_font_size_override("font_size", 34)
	titulo.add_theme_color_override("font_color", Color("ffd58a"))

	erro_label.text = ""
	erro_label.visible = false
	erro_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	erro_label.add_theme_color_override("font_color", Color("ffb5b5"))

	if tocar_musica_menu:
		AudioManager.play_music(MUSICA_MENU)


func _caixa(cor: String, borda: String) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(cor)
	estilo.border_color = Color(borda)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.content_margin_left = 12.0
	estilo.content_margin_right = 12.0
	return estilo


func _som_botao() -> void:
	AudioManager.play_sfx(SOM_BOTAO)


func trocar_tela(caminho: String) -> bool:
	var erro := get_tree().change_scene_to_file(caminho)

	if erro != OK:
		mostrar_erro("Não foi possível abrir a tela. Código: %d" % erro)
		return false

	return true


func iniciar_partida() -> void:
	if not trocar_tela(PRIMEIRA_FASE):
		return

	GerenciadorPartida.concluir_fase()
	GerenciadorPartida.tentativas = 1

	AudioManager.stop_music()
	AudioManager.stop_all_sfx()
	AudioManager.play_music(
		preload("res://assets/music/musica2.mp3")
	)


func mostrar_erro(texto: String) -> void:
	erro_label.text = texto
	erro_label.visible = true


func configurar_saida(botao: Button) -> void:
	# Na versão Web, o jogador fecha a aba pelo navegador.
	botao.visible = not OS.has_feature("web")
	botao.pressed.connect(get_tree().quit)
