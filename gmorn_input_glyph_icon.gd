extends TextureRect

const Glyph := preload("gmorn_input_glyph.gd")
const Hint := preload("gmorn_input_hint_label.gd")

## GUIの決定より後、ゲーム側の `_unhandled_input()`より前に親ボタンを押すため、_shortcut_input()で受ける。
## 機器の絵がなくても割り当ては有効。

@export var glyph: Glyph
## 切ると絵を出すだけになる。開閉のように釦が隠れても効かせたい操作は 呼び出し側で同じ `glyph` を使う。
@export var presses_parent := true

var _held := false

func _ready() -> void:
	add_to_group(Hint.GROUP)
	set_pad_active(Hint.pad_active)

func set_pad_active(value: bool) -> void:
	texture = glyph.texture_for(value) if glyph != null else null
	visible = texture != null

func _shortcut_input(event: InputEvent) -> void:
	var button := get_parent() as BaseButton
	if not presses_parent or glyph == null or button == null or not glyph.matches(event):
		return
	# 前面のモーダル（GMornUIModal）が背面を止めている間は、背面の釦を押さない。
	if not button.is_visible_in_tree() or button.disabled \
			or button.get_mouse_filter_with_override() == Control.MOUSE_FILTER_IGNORE:
		_held = false
		return
	get_viewport().set_input_as_handled()
	# 押下と離しを分けて流す。`GMornButton` は `button_down` で押下の色と決定音を出す。
	if event.is_pressed():
		_held = true
		button.button_down.emit()
	elif _held:
		_held = false
		button.button_up.emit()
		button.pressed.emit()
