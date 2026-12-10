extends Node

const ARQUIVO := "user://configuracoes.cfg"
const VOLUMES_PADRAO := {&"Master": 0.8, &"Music": 0.6, &"SFX": 0.8}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var config := ConfigFile.new()
	var erro := config.load(ARQUIVO)
	if erro != OK and erro != ERR_FILE_NOT_FOUND:
		push_warning("Não foi possível ler as configurações: %d" % erro)

	for canal: StringName in VOLUMES_PADRAO:
		var valor: Variant = config.get_value(
			"volumes", String(canal), VOLUMES_PADRAO[canal]
		)
		var volume: float = float(VOLUMES_PADRAO[canal])

		if (valor is float or valor is int) and is_finite(float(valor)):
			volume = clampf(float(valor), 0.0, 1.0)

		AudioManager.set_volume(canal, volume)

	for canal: StringName in [&"Music", &"SFX"]:
		var valor: Variant = config.get_value(
			"silenciado", String(canal), false
		)
		AudioManager.set_muted(canal, valor if valor is bool else false)


func definir_volume(canal: StringName, volume: float) -> void:
	AudioManager.set_volume(canal, volume)


func definir_ativo(canal: StringName, ativo: bool) -> void:
	AudioManager.set_muted(canal, not ativo)


func restaurar_padrao() -> void:
	for canal: StringName in VOLUMES_PADRAO:
		AudioManager.set_volume(canal, float(VOLUMES_PADRAO[canal]))

	AudioManager.set_muted(&"Music", false)
	AudioManager.set_muted(&"SFX", false)


func salvar() -> Error:
	var config := ConfigFile.new()

	for canal: StringName in VOLUMES_PADRAO:
		config.set_value(
			"volumes", String(canal), AudioManager.get_volume(canal)
		)

	for canal: StringName in [&"Music", &"SFX"]:
		config.set_value(
			"silenciado", String(canal), AudioManager.is_muted(canal)
		)

	return config.save(ARQUIVO)
