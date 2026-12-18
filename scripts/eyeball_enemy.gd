extends EnemyBase

@export var sight_range: float = 165.0
@export var fire_interval: float = 2.2
@export var bob_amplitude: float = 6.0
@export var bob_speed: float = 2.4

@onready var sprite: Sprite2D = $Sprite2D

const PROJECTILE_SCENE := preload("res://scenes/enemies/eyeball_projectile.tscn")

var _anchor_pos: Vector2
var _time: float = 0.0
var _fire_timer: float = 1.1

func _ready() -> void:
	max_hp = 2
	mass = 0.8
	uses_gravity = false
	super._ready()
	_anchor_pos = position
	_time = randf() * TAU

func _physics_process(delta: float) -> void:
	if _dead:
		return
	_time += delta * bob_speed
	_hit_stun = maxf(0.0, _hit_stun - delta)

	var target_pos := _anchor_pos + Vector2(0.0, sin(_time) * bob_amplitude)
	var spring_force := (target_pos - position) * 18.0 - velocity * 3.5
	velocity += (spring_force / maxf(0.1, mass)) * delta
	move_and_slide()

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null:
		var to_player := (player.global_position + Vector2(0, -12)) - global_position
		sprite.flip_h = to_player.x > 0.0
		_fire_timer -= delta
		if to_player.length() <= sight_range and _fire_timer <= 0.0:
			_fire_timer = fire_interval
			_shoot_at(to_player.normalized())

func _shoot_at(dir: Vector2) -> void:
	if get_parent() == null:
		return
	var proj := PROJECTILE_SCENE.instantiate()
	proj.position = position + dir * 10.0
	proj.direction = dir
	get_parent().add_child(proj)
