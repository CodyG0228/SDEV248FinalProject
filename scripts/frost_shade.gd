extends EnemyBase

@export var patrol_speed: float = 30.0
@export var chase_speed: float = 54.0
@export var detect_range: float = 105.0
@export var lunge_range: float = 36.0
@export var lunge_impulse: float = 115.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var floor_ray: RayCast2D = $FloorRay
@onready var wall_ray: RayCast2D = $WallRay

var _attack_cooldown: float = 0.0
var _attacking: bool = false

func _ready() -> void:
	max_hp = 2
	mass = 1.0
	super._ready()
	sprite.animation_finished.connect(_on_anim_finished)
	sprite.play("idle")
	_update_rays()

func _physics_process(delta: float) -> void:
	if _dead:
		return
	_apply_base_physics(delta)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)

	if _hit_stun > 0.0:
		move_and_slide()
		return

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var dist_vec := Vector2.INF
	if player != null:
		dist_vec = player.global_position - global_position

	if _attacking:
		velocity.x = move_toward(velocity.x, 0.0, 90.0 * delta)
		move_and_slide()
		return

	if player != null and absf(dist_vec.x) <= detect_range and absf(dist_vec.y) <= 38.0:
		var dir_to_player := signf(dist_vec.x)
		if dir_to_player != 0.0:
			facing_dir = dir_to_player
			_update_rays()
		if absf(dist_vec.x) <= lunge_range and _attack_cooldown <= 0.0:
			_start_lunge()
		elif floor_ray.is_colliding() and not wall_ray.is_colliding():
			velocity.x = move_toward(velocity.x, facing_dir * chase_speed, 220.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 220.0 * delta)
	else:
		if is_on_floor() and (not floor_ray.is_colliding() or wall_ray.is_colliding()):
			facing_dir = -facing_dir
			_update_rays()
		velocity.x = move_toward(velocity.x, facing_dir * patrol_speed, 160.0 * delta)

	move_and_slide()
	if absf(velocity.x) > 4.0:
		if sprite.animation != &"walk":
			sprite.play("walk")
	else:
		if sprite.animation != &"idle":
			sprite.play("idle")

func _start_lunge() -> void:
	_attacking = true
	_attack_cooldown = 1.25
	sprite.play("attack")
	apply_impulse(Vector2(facing_dir * lunge_impulse, -35.0))

func _on_anim_finished() -> void:
	if sprite.animation == &"attack":
		_attacking = false
		sprite.play("idle")

func _update_rays() -> void:
	sprite.flip_h = facing_dir < 0.0
	floor_ray.position.x = 8.0 * facing_dir
	wall_ray.target_position.x = 11.0 * facing_dir
