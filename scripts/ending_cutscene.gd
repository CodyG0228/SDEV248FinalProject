extends Control

@export var is_success: bool = true

@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/Margin/VBox/SpeakerLabel
@onready var body_label: Label = $DialoguePanel/Margin/VBox/BodyLabel
@onready var hint_label: Label = $DialoguePanel/Margin/VBox/HintLabel
@onready var summary_panel: PanelContainer = $SummaryPanel
@onready var heading_label: Label = $SummaryPanel/Margin/VBox/HeadingLabel
@onready var stats_label: Label = $SummaryPanel/Margin/VBox/StatsLabel
@onready var primary_btn: Button = $SummaryPanel/Margin/VBox/Buttons/PrimaryButton
@onready var secondary_btn: Button = $SummaryPanel/Margin/VBox/Buttons/SecondaryButton
@onready var fade_rect: ColorRect = $FadeRect

var _beats: Array = []
var _beat_index: int = 0
var _typing: bool = false
var _char_progress: float = 0.0
var _last_blip: int = -1
var _showing_summary: bool = false
var _transitioning: bool = false

func _ready() -> void:
	GameState.is_gameplay_active = false
	summary_panel.visible = false
	dialogue_panel.visible = true

	AudioManager.play_bgm("res://assets/audio/deeper_into_it.mp3", -6.0)
	if is_success:
		_beats = GameText.ENDING_SUCCESS_DIALOGUE
		heading_label.text = GameText.ENDING_SUCCESS_HEADING
		primary_btn.text = GameText.ENDING_SUCCESS_PRIMARY_BTN
		secondary_btn.text = GameText.ENDING_SUCCESS_SECONDARY_BTN
	else:
		_beats = GameText.ENDING_FAILURE_DIALOGUE
		heading_label.text = GameText.ENDING_FAILURE_HEADING
		primary_btn.text = GameText.ENDING_FAILURE_PRIMARY_BTN
		secondary_btn.text = GameText.ENDING_FAILURE_SECONDARY_BTN

	var total_secs := int(GameState.elapsed_time)
	var mins := floori(float(total_secs) / 60.0)
	var secs := total_secs % 60
	stats_label.text = "Memory Shards: %d / %d   |   Foes Defeated: %d   |   Time: %02d:%02d" % [
		GameState.memory_shards,
		GameState.total_shards,
		GameState.enemies_defeated,
		mins,
		secs
	]

	primary_btn.pressed.connect(_on_primary_pressed)
	secondary_btn.pressed.connect(_on_secondary_pressed)

	var ps := get_node_or_null("Stage/PlayerSprite")
	if ps is AnimatedSprite2D:
		ps.play("idle")
	var ds := get_node_or_null("Stage/DeathSprite")
	if ds is AnimatedSprite2D:
		ds.play("idle")

	fade_rect.color = Color(1, 1, 1, 1) if is_success else Color(0, 0, 0, 1)
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 0.0, 0.85)
	_start_beat(0)

func _start_beat(idx: int) -> void:
	if _beats.is_empty():
		_show_summary()
		return
	_beat_index = idx
	var entry: Variant = _beats[idx]
	var spk: String = ""
	var txt: String = ""
	if entry is Dictionary:
		spk = str(entry.get("speaker", ""))
		txt = str(entry.get("text", ""))
	else:
		txt = str(entry)
	speaker_label.text = spk
	speaker_label.visible = not spk.is_empty()
	body_label.text = txt
	body_label.visible_characters = 0
	_char_progress = 0.0
	_last_blip = -1
	_typing = true
	hint_label.text = GameText.DIALOGUE_TYPING_HINT

func _process(delta: float) -> void:
	if _typing:
		_char_progress += delta * 36.0
		var total: int = body_label.text.length()
		var count: int = mini(int(_char_progress), total)
		if count > _last_blip and count % 3 == 1:
			_last_blip = count
			AudioManager.play_sfx("res://assets/audio/key_click.wav", -8.0, 0.06)
		body_label.visible_characters = count
		if count >= total:
			_finish_typing()

func _finish_typing() -> void:
	_typing = false
	body_label.visible_characters = -1
	hint_label.text = GameText.ENDING_CONTINUE_HINT

func _unhandled_input(event: InputEvent) -> void:
	if _transitioning or _showing_summary:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		if _typing:
			_finish_typing()
		else:
			var next_idx := _beat_index + 1
			if next_idx < _beats.size():
				_start_beat(next_idx)
			else:
				_show_summary()

func _show_summary() -> void:
	_showing_summary = true
	dialogue_panel.visible = false
	summary_panel.visible = true
	primary_btn.grab_focus()

func _on_primary_pressed() -> void:
	if is_success:
		_go_to("res://scenes/intro_cutscene.tscn")
	else:
		_go_to("res://scenes/level_2.tscn")

func _on_secondary_pressed() -> void:
	if is_success:
		_go_to("res://scenes/level_2.tscn")
	else:
		_go_to("res://scenes/intro_cutscene.tscn")

func _go_to(scene_path: String) -> void:
	if _transitioning:
		return
	_transitioning = true
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 0.55)
	tw.tween_callback(func() -> void:
		get_tree().change_scene_to_file(scene_path)
	)
