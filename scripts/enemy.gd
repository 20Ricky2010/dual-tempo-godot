extends CharacterBody2D

@export var speed := 200.0
@export var gravity := 900.0
@export var jump_impulse := 0.0 # lo dejamos por si quieres que salte después
@export var attack_distance := 65.0
@export var approach_distance := 90.0 # se acerca hasta esta distancia
@export var backoff_distance := 55.0 # si está más cerca, se aleja un poco
@export var perfect_damage := 25
@export var good_damage := 15
@export var health := 150

@onready var player = get_node("../Player")
@onready var beat_manager = get_node("../BeatManager")
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var beat_counter := 0
var can_attack := false
var facing_dir := 1
var is_attacking := false


func _ready():
	beat_manager.beat_flash.connect(_on_beat_flash)
	_setup_anim_from_player()
	_apply_invert_shader()


func _physics_process(delta):
	if player == null:
		return

	# =============== GRAVEDAD =======================
	if not is_on_floor():
		velocity.y += gravity * delta

	# =============== MOVIMIENTO =====================
	var dist = global_position.distance_to(player.global_position)
	var dir = (player.global_position - global_position).normalized()

	if is_attacking:
		velocity.x = 0
		can_attack = dist <= attack_distance
	elif dist > approach_distance:
		velocity.x = dir.x * speed
		can_attack = false
	elif dist < backoff_distance:
		velocity.x = -dir.x * speed * 0.6 # retrocede suave si está demasiado cerca
		can_attack = dist <= attack_distance
	else:
		velocity.x = 0
		can_attack = dist <= attack_distance

	if abs(velocity.x) > 1:
		facing_dir = sign(velocity.x)

	# Animación sencilla: correr cuando se mueve, idle si no
	if anim and anim.sprite_frames and not is_attacking:
		if abs(velocity.x) > 10:
			anim.play("Run")
		else:
			anim.play("Idle")
		anim.flip_h = facing_dir < 0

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
	_play_attack_animation()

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
	get_tree().change_scene_to_file("res://scenes/victory.tscn")


func _play_attack_animation() -> void:
	if anim == null or is_attacking:
		return
	if not anim.sprite_frames or not anim.sprite_frames.has_animation("Attack"):
		return
	is_attacking = true
	anim.flip_h = facing_dir < 0
	anim.sprite_frames.set_animation_loop("Attack", false)
	anim.play("Attack")
	await anim.animation_finished
	is_attacking = false


func _setup_anim_from_player():
	if anim == null:
		return
	var player_anim: AnimatedSprite2D = player.get_node_or_null("AnimatedSprite2D")
	if player_anim:
		anim.sprite_frames = player_anim.sprite_frames
		anim.animation = "Idle"
		anim.play("Idle")


func _apply_invert_shader():
	if anim == null:
		return
	var shader = Shader.new()
	shader.code = """
		shader_type canvas_item;
		void fragment() {
			vec4 mod_col = COLOR;
			vec4 tex = texture(TEXTURE, UV);
			COLOR = vec4(vec3(1.0) - tex.rgb, tex.a) * mod_col;
		}
	"""
	var mat = ShaderMaterial.new()
	mat.shader = shader
	anim.material = mat
