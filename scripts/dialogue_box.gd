extends CanvasLayer

signal dialogue_opened
signal dialogue_closed

@onready var panel: PanelContainer = $PanelContainer
@onready var speaker_label: Label = $PanelContainer/MarginContainer/VBoxContainer/SpeakerLabel
@onready var body_label: Label = $PanelContainer/MarginContainer/VBoxContainer/BodyLabel
@onready var hint_label: Label = $PanelContainer/MarginContainer/VBoxContainer/HintLabel

var _lines: Array = []
var _default_speaker: String = ""
var _line_index: int = 0
var _typing: bool = false
var _char_progress: float = 0.0
var _chars_per_second: float = 42.0
var _last_blip_char: int = -1
var is_open: bool = false
var _closed_at_msec: int = -1000

func can_start_interaction() -> bool:
	return not is_open and (Time.get_ticks_msec() - _closed_at_msec) > 120

func _ready() -> void:
	panel.visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_dialogue(lines, speaker: String = "") -> void:
	_lines = Array(lines)
	if _lines.is_empty():
		return
	_default_speaker = speaker
	_line_index = 0
	is_open = true
	panel.visible = true
	_start_line()
	dialogue_opened.emit()

func _start_line() -> void:
	var entry: Variant = _lines[_line_index]
	var line_speaker: String = _default_speaker
	var line_text: String = ""
	if entry is Dictionary:
		line_speaker = str(entry.get("speaker", _default_speaker))
		line_text = str(entry.get("text", ""))
	else:
		line_text = str(entry)

	speaker_label.text = line_speaker
	speaker_label.visible = not line_speaker.is_empty()
	body_label.text = line_text
	body_label.visible_characters = 0
	_char_progress = 0.0
	_last_blip_char = -1
	_typing = true
	hint_label.text = GameText.DIALOGUE_TYPING_HINT

func _process(delta: float) -> void:
	if not is_open:
		return
	if _typing:
		_char_progress += delta * _chars_per_second
		var total: int = body_label.text.length()
		var count: int = mini(int(_char_progress), total)
		if count > _last_blip_char and count % 3 == 1:
			_last_blip_char = count
			AudioManager.play_sfx("res://assets/audio/key_click.wav", -8.0, 0.06)
		body_label.visible_characters = count
		if count >= total:
			_finish_typing()

func _finish_typing() -> void:
	_typing = false
	body_label.visible_characters = -1
	if _line_index < _lines.size() - 1:
		hint_label.text = GameText.DIALOGUE_NEXT_HINT
	else:
		hint_label.text = GameText.DIALOGUE_CLOSE_HINT

func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _typing:
			_finish_typing()
		else:
			_line_index += 1
			if _line_index < _lines.size():
				_start_line()
			else:
				close()

func close() -> void:
	is_open = false
	_closed_at_msec = Time.get_ticks_msec()
	panel.visible = false
	_lines = []
	dialogue_closed.emit()
