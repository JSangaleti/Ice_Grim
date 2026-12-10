extends CanvasLayer

const CENA_OPCOES: PackedScene = preload(
	"res://scenes/ui/opcoes.tscn"
)

var _opcoes: TelaOpcoes


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("ui_cancel") or evento.is_echo():
		return

	if is_instance_valid(_opcoes) or get_tree().paused:
		return

	get_viewport().set_input_as_handled()
	_abrir()


func _abrir() -> void:
	var instancia := CENA_OPCOES.instantiate()
	var tela := instancia as TelaOpcoes

	if tela == null:
		instancia.free()
		push_error("A cena de opções precisa usar opcoes.gd na raiz.")
		return

	_opcoes = tela
	_opcoes.modo_pausa = true
	_opcoes.fechar_solicitado.connect(_fechar)

	get_tree().paused = true
	add_child(_opcoes)


func _fechar() -> void:
	if is_instance_valid(_opcoes):
		_opcoes.queue_free()

	_opcoes = null
	get_tree().paused = false


func _exit_tree() -> void:
	if is_instance_valid(_opcoes):
		get_tree().paused = false
