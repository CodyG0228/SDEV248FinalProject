extends Area2D

@export var respawn_position: Vector2 = Vector2(440, 140)
@export var damage: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body == null:
		return
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage, body.global_position + Vector2(0, 10), 60.0)
		if GameState.health > 0:
			body.global_position = respawn_position
			body.velocity = Vector2.ZERO
	elif body.is_in_group("enemies"):
		body.queue_free()
