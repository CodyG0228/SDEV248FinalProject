extends EnemyBase

@export var patrol_speed: float = 18.0
@export var charge_speed: float = 38.0
@export var detect_range: float = 95.0
@export var slam_range: float = 34.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var floor_ray: RayCast2D = $FloorRay
@onready var wall_ray: RayCast2D = $WallRay

var _slam_cooldown: float = 0.0
var _slamming: bool = false

func _ready() -> void:
	max_hp = 4
	mass = 2.6
	knockback_to_player = 185.0
	drop_heart_on_death = true
	super._ready()
	sprite.animation_finished.connect(_on_anim_finished)
	sprite.play("idle")
	_update_rays()

func _physics_process(delta: float) -> void:
	if _dead:
		return
	_apply_base_physics(delta)
	_slam_cooldown = maxf(0.0, _slam_cooldown - delta)

	if _hit_stun > 0.0:
		move_and_slide()
		return

	if _slamming:
		velocity.x = move_toward(velocity.x, 0.0, 120.0 * delta)
		move_and_slide()
		return

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var dist_vec := Vector2.INF
	if player != null:
		dist_vec = player.global_position - global_position

	if player != null and absf(dist_vec.x) <= detect_range and absf(dist_vec.y) <= 40.0:
		var dir_to_player := signf(dist_vec.x)
		if dir_to_player != 0.0:
			facing_dir = dir_to_player
			_update_rays()
		if absf(dist_vec.x) <= slam_range and _slam_cooldown <= 0.0:
			_start_slam()
		elif floor_ray.is_colliding() and not wall_ray.is_colliding():
			velocity.x = move_toward(velocity.x, facing_dir * charge_speed, 110.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 140.0 * delta)
	else:
		if is_on_floor() and (not floor_ray.is_colliding() or wall_ray.is_colliding()):
			facing_dir = -facing_dir
			_update_rays()
		velocity.x = move_toward(velocity.x, facing_dir * patrol_speed, 90.0 * delta)

	move_and_slide()
	if absf(velocity.x) > 3.0:
		if sprite.animation != &"walk":
			sprite.play("walk")
	else:
		if sprite.animation != &"idle":
			sprite.play("idle")

func _start_slam() -> void:
	_slamming = true
	_slam_cooldown = 1.65
	sprite.play("attack")
	apply_impulse(Vector2(facing_dir * 160.0, -25.0))

func _on_anim_finished() -> void:
	if sprite.animation == &"attack":
		_slamming = false
		sprite.play("idle")

func _update_rays() -> void:
	sprite.flip_h = facing_dir < 0.0
	floor_ray.position.x = 10.0 * facing_dir
	wall_ray.target_position.x = 13.0 * facing_dir
