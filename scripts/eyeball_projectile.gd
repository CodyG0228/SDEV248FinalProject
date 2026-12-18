extends Area2D

@export var speed: float = 98.0
@export var damage: int = 1
@export var lifetime: float = 2.6

var direction: Vector2 = Vector2.LEFT

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body == null:
		return
	if body.is_in_group("enemies"):
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage, global_position, 130.0)
		queue_free()
	elif body is StaticBody2D or body is TileMapLayer or body is RigidBody2D:
		queue_free()
