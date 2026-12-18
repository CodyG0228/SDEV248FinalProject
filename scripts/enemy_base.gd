extends CharacterBody2D
class_name EnemyBase

@export var max_hp: int = 2
@export var mass: float = 1.0
@export var gravity: float = 540.0
@export var uses_gravity: bool = true
@export var contact_damage: int = 1
@export var knockback_to_player: float = 145.0
@export var ground_friction: float = 9.0
@export var drop_heart_on_death: bool = false

var hp: int = 2
var facing_dir: float = -1.0
var _hit_stun: float = 0.0
var _dead: bool = false

const HEART_SCENE := preload("res://scenes/pickups/warmth_heart.tscn")

func _ready() -> void:
	hp = max_hp
	add_to_group("enemies")
	var hurtbox := get_node_or_null("ContactArea")
	if hurtbox is Area2D:
		hurtbox.body_entered.connect(_on_contact_body_entered)

func apply_impulse(impulse: Vector2) -> void:
	velocity += impulse / maxf(0.1, mass)

func get_contact_damage() -> int:
	return contact_damage

func take_hit(damage: int, attacker_pos: Vector2, impulse_strength: float) -> void:
	if _dead:
		return
	hp -= damage
	_hit_stun = 0.22
	var away := global_position - attacker_pos
	if away.length_squared() < 0.01:
		away = Vector2(-facing_dir, -0.3)
	var kb_dir := Vector2(signf(away.x) if absf(away.x) > 1.0 else -facing_dir, -0.45).normalized()
	apply_impulse(kb_dir * impulse_strength)
	_flash_hit()
	if hp <= 0:
		_die()

func _flash_hit() -> void:
	var vis := get_node_or_null("AnimatedSprite2D")
	if vis == null:
		vis = get_node_or_null("Sprite2D")
	if vis != null:
		vis.modulate = Color(1.8, 0.45, 0.45, 1.0)
		var tw := create_tween()
		tw.tween_property(vis, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.16)

func _on_contact_body_entered(body: Node2D) -> void:
	if _dead or body == null or not body.is_in_group("player"):
		return
	if body.has_method("take_damage"):
		body.take_damage(contact_damage, global_position, knockback_to_player)
		var away := Vector2(signf(global_position.x - body.global_position.x), -0.25)
		if away.x == 0.0:
			away.x = -facing_dir
		apply_impulse(away.normalized() * (knockback_to_player * 0.45))

func _apply_base_physics(delta: float) -> void:
	if uses_gravity:
		if not is_on_floor():
			velocity.y += gravity * delta
		elif velocity.y > 0.0:
			velocity.y = 0.0
	if _hit_stun > 0.0:
		_hit_stun = maxf(0.0, _hit_stun - delta)
		velocity.x = move_toward(velocity.x, 0.0, ground_friction * 8.0 * delta)

func _die() -> void:
	_dead = true
	GameState.add_enemy_defeated()
	if drop_heart_on_death and get_parent() != null:
		var heart := HEART_SCENE.instantiate()
		heart.position = position + Vector2(0, -10)
		get_parent().call_deferred("add_child", heart)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.22)
	tw.tween_callback(queue_free)
