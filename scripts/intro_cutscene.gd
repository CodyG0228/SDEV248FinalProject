extends Control

const BEAT_VISUALS: Array = [
	{
		"show_title": true,
		"cat_alpha": 0.0,
		"death_alpha": 0.0,
		"cross_alpha": 0.0,
		"sky_modulate": Color(0.75, 0.78, 0.95, 1.0)
	},
	{
		"show_title": false,
		"cat_alpha": 0.9,
		"death_alpha": 0.0,
		"cross_alpha": 1.0,
		"sky_modulate": Color(0.85, 0.85, 1.0, 1.0)
	},
	{
		"show_title": false,
		"cat_alpha": 0.25,
		"death_alpha": 0.0,
		"cross_alpha": 1.0,
		"sky_modulate": Color(0.55, 0.58, 0.78, 1.0)
	},
	{
		"show_title": false,
		"cat_alpha": 0.0,
		"death_alpha": 1.0,
		"cross_alpha": 1.0,
		"sky_modulate": Color(0.72, 0.68, 0.92, 1.0)
	}
]

@onready var sky: Sprite2D = $SceneStage/Sky
@onready var cat: Sprite2D = $SceneStage/CatPicasso
@onready var cross: Sprite2D = $SceneStage/Cross
@onready var player_sprite: AnimatedSprite2D = $SceneStage/PlayerSprite
@onready var death_sprite: AnimatedSprite2D = $SceneStage/DeathSprite
@onready var title_box: VBoxContainer = $TitleBox
@onready var title_label: Label = $TitleBox/TitleLabel
@onready var subtitle_label: Label = $TitleBox/SubtitleLabel
@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/Margin/VBox/SpeakerLabel
@onready var body_label: Label = $DialoguePanel/Margin/VBox/BodyLabel
@onready var hint_label: Label = $DialoguePanel/Margin/VBox/HintLabel
@onready var fade_rect: ColorRect = $FadeRect

var _beats: Array = []
var _beat_index: int = 0
var _typing: bool = false
var _char_progress: float = 0.0
var _last_blip: int = -1
var _transitioning: bool = false

func _ready() -> void:
	_build_beats()
	GameState.is_gameplay_active = false
	AudioManager.play_bgm("res://assets/audio/night_ambience.mp3", -6.0)
	player_sprite.play("idle")
	death_sprite.play("idle")
	fade_rect.color = Color(0, 0, 0, 1)
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 0.0, 0.7)
	_apply_beat(0)

func _build_beats() -> void:
	_beats.clear()
	_beats.append({
		"title": GameText.INTRO_TITLE,
		"subtitle": GameText.INTRO_SUBTITLE,
		"speaker": "",
		"text": "",
		"show_title": true,
		"cat_alpha": BEAT_VISUALS[0]["cat_alpha"],
		"death_alpha": BEAT_VISUALS[0]["death_alpha"],
		"cross_alpha": BEAT_VISUALS[0]["cross_alpha"],
		"sky_modulate": BEAT_VISUALS[0]["sky_modulate"]
	})
	for i in range(GameText.INTRO_LINES.size()):
		var line: Dictionary = GameText.INTRO_LINES[i]
		var vis: Dictionary = BEAT_VISUALS[mini(i + 1, BEAT_VISUALS.size() - 1)]
		_beats.append({
			"title": "",
			"subtitle": "",
			"speaker": line.get("speaker", ""),
			"text": line.get("text", ""),
			"show_title": false,
			"cat_alpha": vis["cat_alpha"],
			"death_alpha": vis["death_alpha"],
			"cross_alpha": vis["cross_alpha"],
			"sky_modulate": vis["sky_modulate"]
		})

func _apply_beat(idx: int) -> void:
	_beat_index = idx
	var b: Dictionary = _beats[idx]
	var show_title: bool = b["show_title"]
	title_box.visible = show_title
	dialogue_panel.visible = not show_title

	if show_title:
		title_label.text = b["title"]
		subtitle_label.text = b["subtitle"]
		_typing = false
	else:
		speaker_label.text = b["speaker"]
		speaker_label.visible = not String(b["speaker"]).is_empty()
		body_label.text = b["text"]
		body_label.visible_characters = 0
		_char_progress = 0.0
		_last_blip = -1
		_typing = true
		hint_label.text = GameText.DIALOGUE_TYPING_HINT

	var tw := create_tween().set_parallel(true)
	tw.tween_property(sky, "modulate", b["sky_modulate"], 0.6)
	tw.tween_property(cat, "modulate:a", b["cat_alpha"], 0.6)
	tw.tween_property(cross, "modulate:a", b["cross_alpha"], 0.6)
	tw.tween_property(death_sprite, "modulate:a", b["death_alpha"], 0.8)

func _process(delta: float) -> void:
	if _typing:
		_char_progress += delta * 38.0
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
	hint_label.text = GameText.INTRO_CONTINUE_HINT

func _unhandled_input(event: InputEvent) -> void:
	if _transitioning:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_start_level_1()
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		if _typing:
			_finish_typing()
		else:
			var next_idx := _beat_index + 1
			if next_idx < _beats.size():
				_apply_beat(next_idx)
			else:
				_start_level_1()

func _start_level_1() -> void:
	if _transitioning:
		return
	_transitioning = true
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 0.65)
	tw.tween_callback(func() -> void:
		get_tree().change_scene_to_file("res://scenes/level_1.tscn")
	)
