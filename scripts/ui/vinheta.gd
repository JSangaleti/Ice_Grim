extends Control

const MENU := "res://scenes/ui/menu_inicial.tscn"

var _abrindo_menu: bool = false

@onready var video: VideoStreamPlayer = $Proporcao/Video


func _ready() -> void:
	AudioManager.stop_all()
	video.finished.connect(_abrir_menu)
	video.play()

	if not video.is_playing():
		push_warning("Não foi possível reproduzir a vinheta. Abrindo o menu.")
		_abrir_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_abrir_menu()


func _abrir_menu() -> void:
	if _abrindo_menu:
		return

	_abrindo_menu = true
	video.stop()
	var erro := get_tree().change_scene_to_file(MENU)

	if erro != OK:
		_abrindo_menu = false
		push_error("Não foi possível abrir o menu. Código: %d" % erro)
