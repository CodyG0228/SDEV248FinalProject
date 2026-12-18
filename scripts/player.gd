extends CharacterBody2D

@export var mass: float = 1.0
@export var move_speed: float = 84.0
@export var ice_max_speed: float = 104.0
@export var ground_accel_force: float = 720.0
@export var air_accel_force: float = 420.0
@export var ice_accel_force: float = 240.0
@export var normal_friction: float = 13.0
@export var ice_friction: float = 1.75
@export var jump_velocity: float = -198.0
@export var gravity: float = 560.0
@export var attack_damage: int = 1
@export var attack_impulse: float = 165.0
@export var push_force: float = 95.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D

var can_move: bool = true
var on_ice: bool = false
var _is_attacking: bool = false
var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _invuln_timer: float = 0.0
var _external_force: Vector2 = Vector2.ZERO
var _hit_this_swing: Array[Node] = []

func _ready() -> void:
	floor_max_angle = deg_to_rad(62.0)
	floor_constant_speed = true
	floor_snap_length = 4.0
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.play("idle")
	if attack_hitbox != null:
		attack_hitbox.monitoring = false
		attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)
		attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)

func apply_force(force: Vector2) -> void:
	_external_force += force

func apply_impulse(impulse: Vector2) -> void:
	velocity += impulse / maxf(0.1, mass)

func _physics_process(delta: float) -> void:
	if _invuln_timer > 0.0:
		_invuln_timer = maxf(0.0, _invuln_timer - delta)
		sprite.modulate.a = 0.45 if int(_invuln_timer * 18.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0

	on_ice = _check_on_ice()

	var net_force := Vector2(0.0, mass * gravity) + _external_force
	_external_force = Vector2.ZERO

	if not is_on_floor():
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	else:
		_coyote_timer = 0.1
		if net_force.y > 0.0:
			net_force.y = 0.0
		if on_ice:
			var normal: Vector2 = get_floor_normal()
			if absf(normal.x) > 0.05:
				var tangent := Vector2(normal.y, -normal.x).normalized()
				var gravity_vec := Vector2(0.0, mass * gravity)
				var downhill_sign := signf(tangent.dot(Vector2(0.0, 1.0)))
				if downhill_sign != 0.0:
					net_force += tangent * downhill_sign * absf(gravity_vec.dot(tangent)) * 1.15

	if not can_move:
		var stop_fric := ice_friction if on_ice else normal_friction
		velocity.x = move_toward(velocity.x, 0.0, move_speed * stop_fric * 0.6 * delta)
		velocity += (net_force / maxf(0.1, mass)) * delta
		move_and_slide()
		if not _is_attacking and sprite.animation != &"idle":
			sprite.play("idle")
		return

	if Input.is_action_just_pressed("jump"):
		_jump_buffer = 0.1
	else:
		_jump_buffer = maxf(0.0, _jump_buffer - delta)

	if Input.is_action_just_pressed("attack") and not _is_attacking:
		_start_attack()

	var direction: float = Input.get_axis("move_left", "move_right")
	var max_vx: float = ice_max_speed if on_ice else move_speed
	var was_over_cap: bool = absf(velocity.x) > max_vx and signf(velocity.x) == signf(direction)
	if direction != 0.0:
		sprite.flip_h = direction < 0.0
		_update_attack_hitbox_facing()
		if not was_over_cap:
			var drive_force: float = ice_accel_force if (is_on_floor() and on_ice) else (ground_accel_force if is_on_floor() else air_accel_force)
			net_force.x += direction * drive_force
	else:
		var friction_rate: float = ice_friction if on_ice else (normal_friction if is_on_floor() else 2.2)
		var friction_force: float = -velocity.x * friction_rate * mass
		net_force.x += friction_force

	var acceleration: Vector2 = net_force / maxf(0.1, mass)
	velocity += acceleration * delta
	if direction != 0.0:
		if was_over_cap:
			velocity.x = move_toward(velocity.x, direction * max_vx, (70.0 if on_ice else 260.0) * delta)
		else:
			velocity.x = clampf(velocity.x, -max_vx, max_vx)
	elif absf(velocity.x) < 1.5 and not on_ice:
		velocity.x = 0.0

	if _jump_buffer > 0.0 and _coyote_timer > 0.0:
		_perform_jump()

	move_and_slide()
	_handle_physics_push_collisions(delta)
	_update_animation(direction)

func _perform_jump() -> void:
	velocity.y = jump_velocity
	_jump_buffer = 0.0
	_coyote_timer = 0.0
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider is RigidBody2D and col.get_normal().y < -0.5:
			collider.apply_central_impulse(Vector2(0.0, absf(jump_velocity) * mass * 0.45))

func _handle_physics_push_collisions(delta: float) -> void:
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider is RigidBody2D:
			var normal := col.get_normal()
			if absf(normal.x) > 0.4:
				var push_dir := Vector2(-normal.x, 0.0)
				collider.apply_central_impulse(push_dir * push_force * delta)
				apply_impulse(-push_dir * (push_force * 0.25) * delta)
		elif collider != null and collider.is_in_group("enemies"):
			if collider.has_method("get_contact_damage") and collider.has_method("get_global_position"):
				take_damage(collider.get_contact_damage(), collider.global_position, 145.0)

func _check_on_ice() -> bool:
	if not is_on_floor():
		return false
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider != null and collider.is_in_group("ice"):
			return true
	return false

func _start_attack() -> void:
	_is_attacking = true
	_hit_this_swing.clear()
	_update_attack_hitbox_facing()
	sprite.play("attack")

func _update_attack_hitbox_facing() -> void:
	if attack_shape == null:
		return
	var dir_sign: float = -1.0 if sprite.flip_h else 1.0
	attack_shape.position.x = 12.0 * dir_sign

func _on_frame_changed() -> void:
	if sprite.animation == &"attack" and attack_hitbox != null:
		var active: bool = sprite.frame >= 1 and sprite.frame <= 2
		attack_hitbox.monitoring = active
		if active:
			_check_overlapping_targets()

func _check_overlapping_targets() -> void:
	for body in attack_hitbox.get_overlapping_bodies():
		_try_hit_target(body)
	for area in attack_hitbox.get_overlapping_areas():
		_try_hit_target(area)

func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	_try_hit_target(body)

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	_try_hit_target(area)

func _try_hit_target(target: Node) -> void:
	if target == null or target == self or target in _hit_this_swing:
		return
	if target.is_in_group("enemies") and target.has_method("take_hit"):
		_hit_this_swing.append(target)
		var dir_vec := Vector2(-1.0 if sprite.flip_h else 1.0, -0.25).normalized()
		target.take_hit(attack_damage, global_position, attack_impulse)
		apply_impulse(-dir_vec * (attack_impulse * 0.32))
	elif target is RigidBody2D:
		_hit_this_swing.append(target)
		var dir_vec := Vector2(-1.0 if sprite.flip_h else 1.0, -0.15).normalized()
		target.apply_central_impulse(dir_vec * attack_impulse * 0.75)
		apply_impulse(-dir_vec * (attack_impulse * 0.28))

func take_damage(amount: int, source_pos: Vector2, knockback_strength: float = 150.0) -> void:
	if _invuln_timer > 0.0 or GameState.health <= 0:
		return
	_invuln_timer = 0.9
	var away: Vector2 = (global_position - source_pos)
	if away.length_squared() < 0.01:
		away = Vector2(-1.0 if not sprite.flip_h else 1.0, -0.4)
	var kb_dir := Vector2(signf(away.x) if absf(away.x) > 1.0 else (-1.0 if not sprite.flip_h else 1.0), -0.65).normalized()
	apply_impulse(kb_dir * knockback_strength)
	GameState.damage_player(amount)

func _update_animation(direction: float) -> void:
	if _is_attacking:
		return
	if absf(direction) > 0.05:
		if sprite.animation != &"walk":
			sprite.play("walk")
	else:
		if sprite.animation != &"idle":
			sprite.play("idle")

func _on_animation_finished() -> void:
	if sprite.animation == &"attack":
		_is_attacking = false
		if attack_hitbox != null:
			attack_hitbox.monitoring = false
		sprite.play("idle")

func set_camera_limits(left: int, top: int, right: int, bottom: int) -> void:
	if camera == null:
		return
	camera.limit_left = left
	camera.limit_top = top
	camera.limit_right = right
	camera.limit_bottom = bottom
