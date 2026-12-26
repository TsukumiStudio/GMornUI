extends SceneTree

const DEVICE := preload("res://addons/gmorn_ui/gmorn_input_device.gd")
const GLYPH := preload("res://addons/gmorn_ui/gmorn_input_glyph.gd")
const GLYPH_ICON := preload("res://addons/gmorn_ui/gmorn_input_glyph_icon.gd")
const HINT := preload("res://addons/gmorn_ui/gmorn_input_hint_label.gd")
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_check_input_prompts()
	if not failed:
		print("GMORN INPUT PROMPTS VERIFY: PASS")
	quit(1 if failed else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)

func _check_input_prompts() -> void:
	var motion := InputEventJoypadMotion.new()
	motion.axis_value = 0.2
	_check(DEVICE.source(motion) == DEVICE.Source.UNCHANGED, "スティックの微小入力で機器表示が切り替わる")
	motion.axis_value = -0.8
	_check(DEVICE.source(motion) == DEVICE.Source.PAD, "スティックを倒してもパッドとして扱わない")
	_check(DEVICE.source(InputEventKey.new()) == DEVICE.Source.KEYBOARD, "キー入力が鍵盤として扱われない")
	_check(DEVICE.source(InputEventMouseButton.new()) == DEVICE.Source.MOUSE, "クリックがマウスとして扱われない")

	var hint := HINT.new()
	hint.text = "Keys"
	hint.pad_text = "Pad"
	root.add_child(hint)
	var icon := GLYPH_ICON.new()
	var glyph := GLYPH.new()
	glyph.pad_texture = GradientTexture1D.new()
	icon.glyph = glyph
	root.add_child(icon)
	HINT.set_device(self, true)
	_check(hint.text == "Pad" and icon.texture == glyph.pad_texture, "パッドへ切り替えても文言と絵が変わらない")
	HINT.set_device(self, false)
	_check(hint.text == "Keys" and not icon.visible, "マウス・鍵盤へ戻してもパッド表示が残る")
	InputMap.add_action(&"verify_glyph")
	var bound := InputEventKey.new()
	bound.physical_keycode = KEY_Z
	InputMap.action_add_event(&"verify_glyph", bound)
	glyph.action = &"verify_glyph"
	var pressed := bound.duplicate() as InputEventKey
	pressed.pressed = true
	var other := pressed.duplicate() as InputEventKey
	other.physical_keycode = KEY_X
	_check(glyph.matches(pressed) and not glyph.matches(other), "インプットマップの割り当てで絵の操作を受けない")
	InputMap.erase_action(&"verify_glyph")
	hint.free()
	icon.free()
