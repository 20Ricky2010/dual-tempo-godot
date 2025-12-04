extends Node

signal beat_flash        # Beat perfecto
signal near_beat         # Dentro del rango de good timing

@export var bpm: float = 115.0
@export var perfect_window_ms: int = 60
@export var good_window_ms: int = 110

var beat_duration: float
var last_beat_index: int = -1
var audio_player: AudioStreamPlayer


func _ready():
	audio_player = get_node("../MusicPlayer") as AudioStreamPlayer

	if audio_player == null:
		push_error("No se encontró MusicPlayer. Revisa ruta.")

	beat_duration = 60.0 / bpm


func get_timing_window() -> String:
	var pos: float = audio_player.get_playback_position()
	var beat_pos: float = fmod(pos, beat_duration)

	var dist: float = min(beat_pos, beat_duration - beat_pos)
	var dist_ms: float = dist * 1000.0

	if dist_ms <= perfect_window_ms:
		return "perfect"
	elif dist_ms <= good_window_ms:
		return "good"
	return "miss"


func _process(_delta: float):
	if audio_player.playing:
		var pos: float = audio_player.get_playback_position()
		var beat_pos: float = fmod(pos, beat_duration)
		var dist_ms: float = min(beat_pos, beat_duration - beat_pos) * 1000.0

		# Señal para PERFECT
		var beat_index: int = int(pos / beat_duration)
		if beat_index != last_beat_index:
			last_beat_index = beat_index
			emit_signal("beat_flash")

		# Señal para GOOD
		if dist_ms <= good_window_ms:
			emit_signal("near_beat")
