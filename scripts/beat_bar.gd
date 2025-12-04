extends ColorRect

var original_color: Color

func _ready():
	original_color = self.color

	# BeatBar está dentro de UI → subir dos niveles
	var bm = get_node("../../BeatManager")
	
	if bm == null:
		push_error("❌ BeatBar no pudo encontrar BeatManager. Revisa ruta.")
		return
	
	bm.beat_flash.connect(_on_beat_flash)


func _on_beat_flash():
	# flash blanco en cada beat
	self.color = Color(1,1,1)

	await get_tree().create_timer(0.1).timeout

	self.color = original_color
