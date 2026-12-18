extends Area2D

signal door_entered

@export var next_scene_path: String = "res://scenes/level_2.tscn"
@export var prompt_text: String = "[E] Enter"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var prompt_label: Label = $PromptLabel
@onready var glow: ColorRect = $LightGlow

var _player_in_range: bool = false
var _is_opening: bool = false
var _base_prompt_y: float = 0.0
var _time: float = 0.0
var _dialogue_box: Node = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	sprite.animation_finished.connect(_on_door_animation_finished)
	sprite.play("closed")
	_base_prompt_y = prompt_label.position.y
	prompt_label.text = prompt_text
	prompt_label.visible = false
	glow.modulate.a = 0.0
	_dialogue_box = get_tree().get_first_node_in_group("dialogue_box")

func _process(delta: float) -> void:
	if prompt_label.visible and not _is_opening:
		_time += delta * 4.0
		prompt_label.position.y = _base_prompt_y + sin(_time) * 1.5

func _unhandled_input(event: InputEvent) -> void:
	if not _player_in_range or _is_opening:
		return
	if _dialogue_box == null:
		_dialogue_box = get_tree().get_first_node_in_group("dialogue_box")
	if _dialogue_box != null:
		if bool(_dialogue_box.get("is_open")):
			return
		if _dialogue_box.has_method("can_start_interaction") and not _dialogue_box.can_start_interaction():
			return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		open_door()

func open_door() -> void:
	if _is_opening:
		return
	_is_opening = true
	prompt_label.visible = false
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("set"):
		player.set("can_move", false)
	sprite.play("open")
	var tween := create_tween()
	tween.tween_property(glow, "modulate:a", 0.75, 0.75)

func _on_door_animation_finished() -> void:
	if sprite.animation != &"open":
		return
	door_entered.emit()
	if not next_scene_path.is_empty() and ResourceLoader.exists(next_scene_path):
		var level := get_tree().current_scene
		if level != null and level.has_method("transition_to_scene"):
			level.transition_to_scene(next_scene_path)
		else:
			get_tree().change_scene_to_file(next_scene_path)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _is_opening:
		return
	_player_in_range = true
	prompt_label.text = prompt_text
	prompt_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_in_range = false
	prompt_label.visible = false
