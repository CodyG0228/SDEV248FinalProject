extends Node

signal health_changed(current_hp: int, max_hp: int)
signal shards_changed(collected: int, total: int)
signal enemies_changed(defeated: int)
signal level_info_changed(level_title: String)
signal player_died

@export var max_health: int = 5

var health: int = 5
var memory_shards: int = 0
var total_shards: int = 0
var enemies_defeated: int = 0
var level_title: String = "Level 1: Outside Home"
var elapsed_time: float = 0.0
var is_gameplay_active: bool = false

func _process(delta: float) -> void:
	if is_gameplay_active:
		elapsed_time += delta

func reset_for_new_game() -> void:
	health = max_health
	memory_shards = 0
	total_shards = 0
	enemies_defeated = 0
	elapsed_time = 0.0
	is_gameplay_active = true
	health_changed.emit(health, max_health)
	shards_changed.emit(memory_shards, total_shards)
	enemies_changed.emit(enemies_defeated)

func set_level_info(title: String, shard_count: int = 0) -> void:
	level_title = title
	total_shards = shard_count
	level_info_changed.emit(level_title)
	shards_changed.emit(memory_shards, total_shards)

func reset_for_level_2(shard_count: int) -> void:
	health = max_health
	memory_shards = 0
	enemies_defeated = 0
	total_shards = shard_count
	is_gameplay_active = true
	health_changed.emit(health, max_health)
	shards_changed.emit(memory_shards, total_shards)
	enemies_changed.emit(enemies_defeated)

func damage_player(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0:
		is_gameplay_active = false
		player_died.emit()

func heal_player(amount: int) -> void:
	health = mini(max_health, health + amount)
	health_changed.emit(health, max_health)

func add_shard() -> void:
	memory_shards += 1
	shards_changed.emit(memory_shards, total_shards)

func add_enemy_defeated() -> void:
	enemies_defeated += 1
	enemies_changed.emit(enemies_defeated)
