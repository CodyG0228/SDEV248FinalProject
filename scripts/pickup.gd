extends Area2D

enum PickupKind { SHARD, HEART }

@export var kind: PickupKind = PickupKind.SHARD
@export var heal_amount: int = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _base_y: float = 0.0
var _time: float = 0.0
var _collected: bool = false

func _ready() -> void:
	_base_y = position.y
	_time = randf() * TAU
	if sprite != null:
		sprite.play("idle")
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta * 3.0
	position.y = _base_y + sin(_time) * 2.0

func _on_body_entered(body: Node2D) -> void:
	if _collected or not body.is_in_group("player"):
		return
	_collected = true
	if kind == PickupKind.SHARD:
		GameState.add_shard()
	else:
		GameState.heal_player(heal_amount)
	queue_free()
