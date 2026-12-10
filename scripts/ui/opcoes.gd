class_name TelaOpcoes
extends "res://scripts/ui/tela_menu.gd"

signal fechar_solicitado

const CENA_CREDITOS: PackedScene = preload(
	"res://scenes/ui/creditos.tscn"
)

var modo_pausa: bool = false
var _creditos: Control

@onready var musica_ativa: CheckButton = \
	$Centro/Painel/Margem/Conteudo/MusicaAtiva

@onready var efeitos_ativos: CheckButton = \
	$Centro/Painel/Margem/Conteudo/EfeitosAtivos


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	tocar_musica_menu = not modo_pausa
	super._ready()

	# Mantém todos os controles visíveis em 1280 × 720.
	theme.default_font_size = 16
	(conteudo.get_node("Titulo") as Label).add_theme_font_size_override(
		"font_size", 28
	)
	conteudo.add_theme_constant_override("separation", 8)

	if modo_pausa:
		$Fundo.hide()
		$Sombra.color = Color(0.0, 0.0, 0.0, 0.7)
		$Centro.anchor_left = 0.0

	(conteudo.get_node("Titulo") as Label).text = \
		"JOGO PAUSADO" if modo_pausa else "OPÇÕES"

	_preparar_volume("Geral", "Volume geral", &"Master")
	_preparar_volume("Musica", "Música", &"Music")
	_preparar_volume("Efeitos", "Efeitos", &"SFX")

	musica_ativa.text = "Música ligada"
	efeitos_ativos.text = "Efeitos sonoros ligados"

	musica_ativa.toggled.connect(_alternar_musica)
	efeitos_ativos.toggled.connect(_alternar_efeitos)

	var creditos := conteudo.get_node("Creditos") as Button
	creditos.text = "Créditos"
	creditos.pressed.connect(_abrir_creditos)

	var restaurar := conteudo.get_node("Restaurar") as Button
	var voltar := conteudo.get_node("Voltar") as Button

	restaurar.text = "Restaurar padrão"
	voltar.text = \
		"Salvar e continuar" if modo_pausa else "Salvar e voltar"

	restaurar.pressed.connect(_restaurar)
	voltar.pressed.connect(_voltar)

	_atualizar_controles()
	(conteudo.get_node("Geral/Slider") as HSlider).grab_focus()


func _preparar_volume(
	nome: String,
	texto: String,
	canal: StringName
) -> void:
	var linha := conteudo.get_node(nome) as HBoxContainer
	linha.add_theme_constant_override("separation", 12)

	var rotulo := linha.get_node("Nome") as Label
	rotulo.text = texto
	rotulo.custom_minimum_size.x = 145.0
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	var slider := linha.get_node("Slider") as HSlider
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(170.0, 32.0)

	var valor := linha.get_node("Valor") as Label
	valor.custom_minimum_size.x = 54.0

	slider.value_changed.connect(
		_alterar_volume.bind(canal, valor)
	)


func _alterar_volume(
	valor: float,
	canal: StringName,
	rotulo: Label
) -> void:
	Configuracoes.definir_volume(canal, valor / 100.0)
	rotulo.text = "%d%%" % roundi(valor)


func _alternar_musica(ativo: bool) -> void:
	Configuracoes.definir_ativo(&"Music", ativo)


func _alternar_efeitos(ativo: bool) -> void:
	Configuracoes.definir_ativo(&"SFX", ativo)


func _atualizar_controles() -> void:
	var canais := {
		"Geral": &"Master",
		"Musica": &"Music",
		"Efeitos": &"SFX"
	}

	for nome: String in canais:
		var linha := conteudo.get_node(nome)
		var valor := roundi(
			AudioManager.get_volume(canais[nome]) * 100.0
		)

		(linha.get_node("Slider") as HSlider).set_value_no_signal(valor)
		(linha.get_node("Valor") as Label).text = "%d%%" % valor

	musica_ativa.set_pressed_no_signal(
		not AudioManager.is_muted(&"Music")
	)
	efeitos_ativos.set_pressed_no_signal(
		not AudioManager.is_muted(&"SFX")
	)


func _restaurar() -> void:
	Configuracoes.restaurar_padrao()
	_atualizar_controles()
	erro_label.visible = false


func _voltar() -> void:
	var erro := Configuracoes.salvar()

	if erro != OK:
		mostrar_erro(
			"Não foi possível salvar. Tente novamente. Código: %d" % erro
		)
		return

	if modo_pausa:
		fechar_solicitado.emit()
	else:
		trocar_tela(MENU)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") and not evento.is_echo():
		get_viewport().set_input_as_handled()
		_voltar()


func _abrir_creditos() -> void:
	if is_instance_valid(_creditos):
		return

	var instancia := CENA_CREDITOS.instantiate()
	var tela := instancia as TelaCreditos

	if tela == null:
		instancia.free()
		mostrar_erro("A cena de créditos precisa usar creditos.gd na raiz.")
		return

	tela.sobreposta = true
	_creditos = tela
	_creditos.tree_exited.connect(_ao_fechar_creditos)
	add_child(_creditos)


func _ao_fechar_creditos() -> void:
	_creditos = null

	if is_inside_tree() and not is_queued_for_deletion():
		(conteudo.get_node("Creditos") as Button).grab_focus()
