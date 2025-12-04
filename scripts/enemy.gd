extends CharacterBody2D

@export var speed := 200.0
@export var gravity := 900.0
@export var jump_impulse := 0.0 # lo dejamos por si quieres que salte después
@export var attack_distance := 65.0
@export var perfect_damage := 25
@export var good_damage := 15
@export var health := 150

@onready var player = get_node("../Player")
@onready var beat_manager = get_node("../BeatManager")

var beat_counter := 0
var can_attack := false


func _ready():
	beat_manager.beat_flash.connect(_on_beat_flash)


func _physics_process(delta):
	if player == null:
		return

	# =============== GRAVEDAD =======================
	if not is_on_floor():
		velocity.y += gravity * delta

	# =============== MOVIMIENTO =====================
	var dist = global_position.distance_to(player.global_position)

	if dist > attack_distance:
		var dir = (player.global_position - global_position).normalized()
		velocity.x = dir.x * speed
		can_attack = false
	else:
		velocity.x = 0
		can_attack = true

	move_and_slide()


# Se ejecuta cada beat real
func _on_beat_flash():
	beat_counter = (beat_counter + 1) % 4

	if not can_attack:
		return

	var timing = beat_manager.get_timing_window()

	match beat_counter:
		1, 3: # SOLO en estos beats intenta atacar
			perform_attack(timing)


func perform_attack(timing: String):
	match timing:
		"perfect":
			print("💥 ENEMY PERFECT HIT!")
			player.receive_damage(perfect_damage)
		"good":
			print("⚔️ ENEMY GOOD HIT!")
			player.receive_damage(good_damage)
		"miss":
			print("😵 ENEMY MISS!")


func receive_damage(amount):
	health -= amount
	print("Enemy Health:", health)
	if health <= 0:
		die()


func die():
	print("💀 Enemy defeated")
	queue_free()
