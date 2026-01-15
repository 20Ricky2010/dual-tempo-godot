extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var is_attacking: bool = false
var is_hurt: bool = false

func play_anim(name: String):
	if anim.animation != name:
		anim.play(name)

@onready var enemy = get_node("../Enemy")

var health := 100

# ← MOVIMIENTO
const SPEED := 200
const JUMP_FORCE := -500
const GRAVITY := 900

# ← DASH
const DASH_SPEED := 500
const DASH_TIME := 0.12
var is_dashing := false
var dash_timer := 0.0

# Combo
var combo: int = 0
var max_combo: int = 0

# Última dirección para dash cuando no hay input
var facing_dir := 1

# ← ATAQUE RÍTMICO (PRO)
@onready var beat_manager = get_node("../BeatManager")
@onready var beat_marker = get_node("../UI/BeatBar/BeatMarker")
@onready var FloatingText = preload("../scenes/floating_text.tscn")

# Daño
const ATTACK_RANGE := 200
const PERFECT_DAMAGE := 30
const GOOD_DAMAGE := 18


# =============================
#   ATAQUE LIMPIO
# =============================
func start_attack():
	if is_attacking:
		return
	
	is_attacking = true
	velocity.x = 0

	# Asegurar que Attack NO tenga loop
	anim.sprite_frames.set_animation_loop("Attack", false)
	anim.sprite_frames.set_animation_speed("Attack", 20.0) # ajusta la velocidad
	
	play_anim("Attack")

	# Esperar hasta que termine la animación
	await anim.animation_finished

	is_attacking = false


func _physics_process(delta):

	# GRAVEDAD
	if not is_on_floor() and not is_dashing:
		velocity.y += GRAVITY * delta

	# DASH activo: mantener velocidad fija y sin caída
	if is_dashing:
		dash_timer -= delta
		velocity.x = facing_dir * DASH_SPEED
		velocity.y = 0
		if dash_timer <= 0:
			is_dashing = false

	var direction := 0
	if Input.is_action_pressed("move_left"):
		direction = -1
	if Input.is_action_pressed("move_right"):
		direction = 1

	if direction != 0:
		facing_dir = direction

	# SALTO
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_dashing and not is_attacking:
		velocity.y = JUMP_FORCE

	# DASH
	if Input.is_action_just_pressed("dash") and not is_dashing and not is_attacking:
		is_dashing = true
		dash_timer = DASH_TIME
		velocity.y = 0
		velocity.x = facing_dir * DASH_SPEED

	# Solo mover si no está atacando ni dashing
	if not is_dashing and not is_attacking:
		velocity.x = direction * SPEED

	# FLIP
	if facing_dir != 0:
		anim.flip_h = facing_dir < 0

	move_and_slide()

	# --------------------
	# ANIMACIONES
	# --------------------
	if is_hurt:
		play_anim("Hurt")
	elif is_attacking:
		play_anim("Attack") # se mantiene hasta que termine
	elif is_dashing:
		play_anim("Run") # reutilizamos run para dash
	elif not is_on_floor():
		play_anim("Idle") # reutilizamos idle para salto
	elif abs(velocity.x) > 10:
		play_anim("Run")
	else:
		play_anim("Idle")


# =============================
#   INPUT ATAQUE
# =============================
func _unhandled_input(event):
	if event.is_action_pressed("attack") and not is_attacking:

		var timing = beat_manager.get_timing_window()
		start_attack() # 🚀 animación fluida garantizada

		var can_damage := false
		if enemy != null and is_instance_valid(enemy):
			if global_position.distance_to(enemy.global_position) <= ATTACK_RANGE:
				can_damage = true

		match timing:

			"perfect":
				combo += 1
				if combo > max_combo: max_combo = combo
				if can_damage: enemy.receive_damage(PERFECT_DAMAGE)
				beat_marker.set_timing_result("perfect")
				show_floating_text("PERFECT!", Color(0.2, 1.0, 0.4))
				show_combo_text()

			"good":
				combo += 1
				if combo > max_combo: max_combo = combo
				if can_damage: enemy.receive_damage(GOOD_DAMAGE)
				beat_marker.set_timing_result("good")
				show_floating_text("GOOD!", Color(1.0, 0.8, 0.2))
				show_combo_text()

			"miss":
				if combo >= 5:
					show_floating_text("Combo Break!", Color(1, 0.2, 0.2))

				combo = 0
				beat_marker.set_timing_result("miss")
				show_floating_text("MISS!", Color(1, 0.3, 0.3))


# =============================
#   DAÑO / MUERTE
# =============================
func receive_damage(amount):
	health -= amount
	is_hurt = true
	play_anim("Hurt")

	var tree = get_tree()
	if tree:
		await tree.create_timer(0.15).timeout
	else:
		return
	is_hurt = false

	if health <= 0:
		die()

func die():
	print("☠️ Player died")
	get_tree().change_scene_to_file("res://scenes/GameOver.tscn")


# =============================
#   FLOAT TEXT SYSTEM
# =============================
func show_floating_text(text: String, color: Color):
	var ft = FloatingText.instantiate()
	ft.text = text
	ft.modulate = color
	ft.position = Vector2(global_position.x, global_position.y - 40)
	var tree = get_tree()
	if tree and tree.current_scene:
		tree.current_scene.add_child(ft)

func show_combo_text():
	if combo <= 1: return

	var ft = FloatingText.instantiate()
	ft.text = "Combo x" + str(combo)
	ft.modulate = Color(0.2, 0.6, 1.0)
	ft.position = Vector2(global_position.x, global_position.y - 70)
	ft.scale = Vector2(1.2, 1.2)
	var tree = get_tree()
	if tree and tree.current_scene:
		tree.current_scene.add_child(ft)
