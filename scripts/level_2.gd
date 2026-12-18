extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var dialogue_box: CanvasLayer = $DialogueBox
@onready var fade_rect: ColorRect = $TransitionLayer/FadeRect
@onready var death_start_sprite: AnimatedSprite2D = $DeathStartNPC/AnimatedSprite2D
@onready var death_start_interact: Area2D = $DeathStartNPC/Interactable
@onready var death_end_sprite: AnimatedSprite2D = $DeathEndNPC/AnimatedSprite2D
@onready var death_end_interact: Area2D = $DeathEndNPC/Interactable
@onready var awakening_gate: Area2D = get_node_or_null("AwakeningGate")

var _transitioning: bool = false

func _ready() -> void:
	var shard_count := get_tree().get_nodes_in_group("memory_shards").size()
	GameState.reset_for_level_2(shard_count)
	GameState.set_level_info(GameText.LEVEL2_TITLE, shard_count)
	GameState.player_died.connect(_on_player_died)
	AudioManager.play_bgm("res://assets/audio/sad_movie_sound.mp3", -6.0)

	if player.has_method("set_camera_limits"):
		player.set_camera_limits(0, 0, 1760, 180)

	if death_start_sprite != null:
		death_start_sprite.play("idle")
	if death_end_sprite != null:
		death_end_sprite.play("idle")

	if death_start_interact != null:
		death_start_interact.prompt_text = GameText.LEVEL2_DEATH_START_PROMPT
		death_start_interact.speaker_name = GameText.LEVEL2_DEATH_START_SPEAKER
		death_start_interact.dialogue_lines = Array(GameText.LEVEL2_DEATH_START_DIALOGUE)
	if death_end_interact != null:
		death_end_interact.prompt_text = GameText.LEVEL2_DEATH_END_PROMPT
		death_end_interact.speaker_name = GameText.LEVEL2_DEATH_END_SPEAKER
		death_end_interact.dialogue_lines = Array(GameText.LEVEL2_DEATH_END_DIALOGUE)
	if awakening_gate != null:
		awakening_gate.prompt_text = GameText.LEVEL2_GATE_PROMPT

	dialogue_box.dialogue_opened.connect(_on_dialogue_opened)
	dialogue_box.dialogue_closed.connect(_on_dialogue_closed)

	fade_rect.color = Color(1.0, 1.0, 1.0, 1.0)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, 0.75)

func _on_dialogue_opened() -> void:
	player.can_move = false

func _on_dialogue_closed() -> void:
	player.can_move = true
	for node in get_tree().get_nodes_in_group("interactables"):
		if node.has_method("refresh_prompt"):
			node.refresh_prompt()

func _on_player_died() -> void:
	if _transitioning:
		return
	_transitioning = true
	player.can_move = false
	fade_rect.color = Color(0.02, 0.02, 0.05, 0.0)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.85)
	tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file("res://scenes/ending_failure.tscn")
	)

func transition_to_scene(scene_path: String) -> void:
	if _transitioning:
		return
	_transitioning = true
	player.can_move = false
	fade_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.75)
	tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(scene_path)
	)
