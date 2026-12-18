extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var death_sprite: AnimatedSprite2D = $DeathNPC/AnimatedSprite2D
@onready var flower_interactable: Area2D = $FlowerInteractable
@onready var cross_interactable: Area2D = $CrossInteractable
@onready var death_interactable: Area2D = $DeathNPC/Interactable
@onready var exit_door: Area2D = get_node_or_null("ExitDoor")
@onready var dialogue_box: CanvasLayer = $DialogueBox
@onready var fade_rect: ColorRect = $TransitionLayer/FadeRect

func _ready() -> void:
	GameState.reset_for_new_game()
	GameState.set_level_info(GameText.LEVEL1_TITLE, 0)
	AudioManager.play_bgm("res://assets/audio/night_ambience.mp3", -6.0)

	if player.has_method("set_camera_limits"):
		player.set_camera_limits(0, 0, 560, 180)
	if death_sprite != null:
		death_sprite.play("idle")

	_setup_dialogue()

	dialogue_box.dialogue_opened.connect(_on_dialogue_opened)
	dialogue_box.dialogue_closed.connect(_on_dialogue_closed)

	fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, 0.6)

func _setup_dialogue() -> void:
	if flower_interactable != null:
		flower_interactable.prompt_text = GameText.LEVEL1_FLOWER_PROMPT
		flower_interactable.speaker_name = GameText.LEVEL1_FLOWER_SPEAKER
		flower_interactable.dialogue_lines = Array(GameText.LEVEL1_FLOWER_DIALOGUE)
	if cross_interactable != null:
		cross_interactable.prompt_text = GameText.LEVEL1_CROSS_PROMPT
		cross_interactable.speaker_name = GameText.LEVEL1_CROSS_SPEAKER
		cross_interactable.dialogue_lines = Array(GameText.LEVEL1_CROSS_DIALOGUE)
	if death_interactable != null:
		death_interactable.prompt_text = GameText.LEVEL1_DEATH_PROMPT
		death_interactable.speaker_name = GameText.LEVEL1_DEATH_SPEAKER
		death_interactable.dialogue_lines = Array(GameText.LEVEL1_DEATH_DIALOGUE)
	if exit_door != null:
		exit_door.prompt_text = GameText.LEVEL1_EXIT_DOOR_PROMPT

func _on_dialogue_opened() -> void:
	player.can_move = false

func _on_dialogue_closed() -> void:
	player.can_move = true
	for node in get_tree().get_nodes_in_group("interactables"):
		if node.has_method("refresh_prompt"):
			node.refresh_prompt()

func transition_to_scene(scene_path: String) -> void:
	player.can_move = false
	fade_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.65)
	tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(scene_path)
	)
