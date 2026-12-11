extends Node2D

const MUSICA_DA_FASE: AudioStream = preload(
	"res://assets/music/musica3-parte1.mp3"
)


func _ready() -> void:
	AudioManager.play_music(MUSICA_DA_FASE)
