extends CanvasLayer

@export var show_combat_counters: bool = true

@onready var hearts_row: HBoxContainer = $MarginContainer/TopRow/LeftBox/HeartsRow
@onready var level_label: Label = $MarginContainer/TopRow/LeftBox/LevelLabel
@onready var shards_label: Label = $MarginContainer/TopRow/RightBox/StatsRow/ShardsLabel
@onready var enemies_label: Label = $MarginContainer/TopRow/RightBox/StatsRow/EnemiesLabel
@onready var stats_row: HBoxContainer = $MarginContainer/TopRow/RightBox/StatsRow
@onready var controls_label: Label = $MarginContainer/TopRow/RightBox/ControlsLabel
@onready var damage_flash: ColorRect = $DamageFlash

var _last_hp: int = -1

func _ready() -> void:
	GameState.health_changed.connect(_on_health_changed)
	GameState.shards_changed.connect(_on_shards_changed)
	GameState.enemies_changed.connect(_on_enemies_changed)
	GameState.level_info_changed.connect(_on_level_info_changed)

	stats_row.visible = show_combat_counters
	controls_label.text = GameText.HUD_CONTROLS_HINT
	_last_hp = GameState.health
	_on_health_changed(GameState.health, GameState.max_health)
	_on_shards_changed(GameState.memory_shards, GameState.total_shards)
	_on_enemies_changed(GameState.enemies_defeated)
	_on_level_info_changed(GameState.level_title)

func _on_health_changed(current_hp: int, max_hp: int) -> void:
	if _last_hp != -1 and current_hp < _last_hp and damage_flash != null:
		damage_flash.color.a = 0.35
		var tw := create_tween()
		tw.tween_property(damage_flash, "color:a", 0.0, 0.35)
	_last_hp = current_hp

	for child in hearts_row.get_children():
		child.queue_free()

	for i in range(max_hp):
		var heart := ColorRect.new()
		heart.custom_minimum_size = Vector2(7, 6)
		if i < current_hp:
			heart.color = Color(0.92, 0.25, 0.28, 1.0)
		else:
			heart.color = Color(0.18, 0.19, 0.25, 0.85)
		hearts_row.add_child(heart)

func _on_shards_changed(collected: int, total: int) -> void:
	if total > 0:
		shards_label.text = "%s: %d/%d" % [GameText.HUD_SHARDS_LABEL, collected, total]
	else:
		shards_label.text = "%s: %d" % [GameText.HUD_SHARDS_LABEL, collected]

func _on_enemies_changed(defeated: int) -> void:
	enemies_label.text = "%s: %d" % [GameText.HUD_FOES_LABEL, defeated]

func _on_level_info_changed(title: String) -> void:
	level_label.text = title
