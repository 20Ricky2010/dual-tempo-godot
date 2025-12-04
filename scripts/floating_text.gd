extends Label

var lifetime := 0.7    # cuánto dura en pantalla
var rise_speed := 35    # velocidad vertical hacia arriba
var fade_speed := 2.0   # velocidad para desvanecer

func _ready():
	modulate.a = 1.0  # alpha a 100%

func _process(delta):
	# subir poquito hacia arriba
	position.y -= rise_speed * delta
	
	# desvanecer
	modulate.a -= fade_speed * delta
	
	# eliminar cuando llegue a 0
	if modulate.a <= 0:
		queue_free()
