extends RefCounted

enum Source { UNCHANGED, MOUSE, KEYBOARD, PAD }

static func source(event: InputEvent, deadzone := 0.5) -> Source:
	if event is InputEventJoypadButton:
		return Source.PAD
	if event is InputEventJoypadMotion:
		return Source.PAD if absf(event.axis_value) > deadzone else Source.UNCHANGED
	if event is InputEventKey:
		return Source.KEYBOARD
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		return Source.MOUSE
	return Source.UNCHANGED

static func add_pad_action(action: StringName, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.device = -1
	event.button_index = button
	if InputMap.has_action(action) and not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)
