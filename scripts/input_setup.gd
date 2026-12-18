extends Node

func _enter_tree() -> void:
	_ensure_key_action("move_left", [KEY_A, KEY_LEFT])
	_ensure_key_action("move_right", [KEY_D, KEY_RIGHT])
	_ensure_key_action("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_ensure_key_action("interact", [KEY_E, KEY_F, KEY_ENTER])
	_ensure_attack_action()
	_ensure_joypad_bindings()

func _ensure_key_action(action_name: StringName, keys: Array[Key]) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		if not _has_key(action_name, key):
			var ev := InputEventKey.new()
			ev.keycode = key
			InputMap.action_add_event(action_name, ev)

func _ensure_attack_action() -> void:
	var action_name := &"attack"
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	if not _has_key(action_name, KEY_J):
		var ev := InputEventKey.new()
		ev.keycode = KEY_J
		InputMap.action_add_event(action_name, ev)
	var has_click := false
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventMouseButton and existing.button_index == MOUSE_BUTTON_LEFT:
			has_click = true
			break
	if not has_click:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event(action_name, mb)

func _has_key(action_name: StringName, key: Key) -> bool:
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and (existing.keycode == key or existing.physical_keycode == key):
			return true
	return false

func _ensure_joypad_bindings() -> void:
	_add_joy_button(&"move_left", JOY_BUTTON_DPAD_LEFT)
	_add_joy_button(&"move_right", JOY_BUTTON_DPAD_RIGHT)
	_add_joy_axis(&"move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis(&"move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_button(&"jump", JOY_BUTTON_A)
	_add_joy_button(&"attack", JOY_BUTTON_X)
	_add_joy_button(&"interact", JOY_BUTTON_Y)
	_add_joy_button(&"interact", JOY_BUTTON_B)

func _add_joy_button(action_name: StringName, btn: JoyButton) -> void:
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventJoypadButton and existing.button_index == btn:
			return
	var jb := InputEventJoypadButton.new()
	jb.button_index = btn
	InputMap.action_add_event(action_name, jb)

func _add_joy_axis(action_name: StringName, axis: JoyAxis, axis_val: float) -> void:
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventJoypadMotion and existing.axis == axis and signf(existing.axis_value) == signf(axis_val):
			return
	var jm := InputEventJoypadMotion.new()
	jm.axis = axis
	jm.axis_value = axis_val
	InputMap.action_add_event(action_name, jm)
