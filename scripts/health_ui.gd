extends Control

@export var player_path: NodePath
@export var enemy_path: NodePath
@export var player_max_health: int = 100
@export var enemy_max_health: int = 150

var player: Node
var enemy: Node

func _ready():
	player = get_node_or_null(player_path)
	enemy = get_node_or_null(enemy_path)
	if player and "health" in player:
		player_max_health = int(player.health)
	if enemy and "health" in enemy:
		enemy_max_health = int(enemy.health)

	if $PlayerHealthBar:
		$PlayerHealthBar.max_value = player_max_health
		$PlayerHealthBar.value = player_max_health
	if $EnemyHealthBar:
		$EnemyHealthBar.max_value = enemy_max_health
		$EnemyHealthBar.value = enemy_max_health

func _process(_delta: float) -> void:
	if player:
		$PlayerHealthBar.value = clamp(float(player.health), 0.0, float(player_max_health))
	if enemy:
		$EnemyHealthBar.value = clamp(float(enemy.health), 0.0, float(enemy_max_health))
