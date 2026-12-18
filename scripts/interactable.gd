extends Area2D

signal interacted(interactable: Area2D)

@export var prompt_text: String = "[E] Inspect"
@export var speaker_name: String = ""
@export var dialogue_lines: Array = []
@export var dialogue_box_path: NodePath
@export var one_shot_auto: bool = false

@onready var prompt_label: Label = $PromptLabel

var _player_in_range: bool = false
var _triggered_auto: bool = false
var _base_prompt_y: float = 0.0
var _time: float = 0.0
var _dialogue_box: Node = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_base_prompt_y = prompt_label.position.y
	prompt_label.text = prompt_text
	prompt_label.visible = false
	if not dialogue_box_path.is_empty():
		_dialogue_box = get_node_or_null(dialogue_box_path)
	if _dialogue_box == null:
		_dialogue_box = get_tree().get_first_node_in_group("dialogue_box")

func _process(delta: float) -> void:
	if prompt_label.visible:
		_time += delta * 4.0
		prompt_label.position.y = _base_prompt_y + sin(_time) * 1.5

func _unhandled_input(event: InputEvent) -> void:
	if not _player_in_range:
		return
	if _is_dialogue_open() or not _can_start_dialogue():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		trigger_interaction()

func trigger_interaction() -> void:
	interacted.emit(self)
	if _dialogue_box == null:
		_dialogue_box = get_tree().get_first_node_in_group("dialogue_box")
	if _dialogue_box != null and not dialogue_lines.is_empty():
		prompt_label.visible = false
		_dialogue_box.show_dialogue(dialogue_lines, speaker_name)
	elif dialogue_lines.is_empty():
		push_warning("Interactable '%s' has no dialogue_lines assigned." % name)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_in_range = true
	if one_shot_auto and not _triggered_auto and not _is_dialogue_open():
		_triggered_auto = true
		trigger_interaction()
		return
	if not _is_dialogue_open():
		prompt_label.text = prompt_text
		prompt_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_in_range = false
	prompt_label.visible = false

func _is_dialogue_open() -> bool:
	if _dialogue_box == null:
		_dialogue_box = get_tree().get_first_node_in_group("dialogue_box")
	return _dialogue_box != null and bool(_dialogue_box.get("is_open"))

func _can_start_dialogue() -> bool:
	if _dialogue_box != null and _dialogue_box.has_method("can_start_interaction"):
		return _dialogue_box.can_start_interaction()
	return not _is_dialogue_open()

func refresh_prompt() -> void:
	if _player_in_range and not _is_dialogue_open():
		prompt_label.text = prompt_text
		prompt_label.visible = true
