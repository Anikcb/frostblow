class_name Controls
## All keys and buttons of the game, in one place.


static func setup() -> void:
	_keys("move_forward", [KEY_W, KEY_UP])
	_keys("move_back", [KEY_S, KEY_DOWN])
	_keys("move_left", [KEY_A])
	_keys("move_right", [KEY_D])
	_keys("turn_left", [KEY_LEFT])
	_keys("turn_right", [KEY_RIGHT])
	_keys("blow", [KEY_SPACE])
	_mouse("blow", MOUSE_BUTTON_LEFT)
	_keys("ultimate", [KEY_Q])
	_mouse("ultimate", MOUSE_BUTTON_RIGHT)
	_keys("start", [KEY_ENTER, KEY_KP_ENTER])
	_keys("pause", [KEY_ESCAPE, KEY_P])


static func _keys(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key: Key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
		# Pause must always work, so also accept the key by its printed name.
		if action == &"pause":
			var named := InputEventKey.new()
			named.keycode = key
			InputMap.action_add_event(action, named)


static func _mouse(action: StringName, button: MouseButton) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)
