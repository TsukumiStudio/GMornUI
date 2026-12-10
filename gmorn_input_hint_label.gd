extends Label

## 最後に触った機器がパッドなら `pad_text`、鍵盤・マウスならシーンに書いた `text` を出す。
## `set_device` は機器が変わったときだけ表示を更新する。

const GROUP := &"input_hint"

static var pad_active := false

@export_multiline var pad_text := ""

var _keyboard_text := ""

func _ready() -> void:
	_keyboard_text = text
	add_to_group(GROUP)
	set_pad_active(pad_active)

func set_pad_active(value: bool) -> void:
	text = pad_text if value and not pad_text.is_empty() else _keyboard_text


static func set_device(tree: SceneTree, use_pad: bool) -> void:
	if pad_active == use_pad:
		return
	pad_active = use_pad
	tree.call_group(GROUP, "set_pad_active", use_pad)
