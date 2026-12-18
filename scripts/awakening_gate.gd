extends Area2D

@export var next_scene_path: String = "res://scenes/ending_success.tscn"
@export var prompt_text: String = "[E] Wake Up"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var prompt_label: Label = $PromptLabel

var _player_in_range: bool = false
var _activated: bool = false
var _base_prompt_y: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	sprite.play("idle")
	_base_prompt_y = prompt_label.position.y
	prompt_label.text = prompt_text
	prompt_label.visible = false

func _process(delta: float) -> void:
	if prompt_label.visible and not _activated:
		_time += delta * 4.0
		prompt_label.position.y = _base_prompt_y + sin(_time) * 1.5

func _unhandled_input(event: InputEvent) -> void:
	if not _player_in_range or _activated:
		return
	var dlg := get_tree().get_first_node_in_group("dialogue_box")
	if dlg != null and bool(dlg.get("is_open")):
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_activate()

func _activate() -> void:
	_activated = true
	prompt_label.visible = false
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player.set("can_move", false)
	var level := get_tree().current_scene
	if level != null and level.has_method("transition_to_scene"):
		level.transition_to_scene(next_scene_path)
	else:
		get_tree().change_scene_to_file(next_scene_path)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _activated:
		return
	_player_in_range = true
	prompt_label.text = prompt_text
	prompt_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_in_range = false
	prompt_label.visible = false
