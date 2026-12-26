extends Resource

## 作品側の絵と操作の割り当てをまとめる。

@export var keyboard_texture: Texture2D
@export var pad_texture: Texture2D
## 受ける操作の名前（プロジェクト設定の「インプットマップ」）。空のときだけ `events` を使う。
@export var action: StringName
## `action` を使わない場合に受ける入力。鍵は `physical_keycode` で書く（配列に左右されない）。
@export var events: Array[InputEvent] = []

func texture_for(pad: bool) -> Texture2D:
	return pad_texture if pad else keyboard_texture

func matches(event: InputEvent) -> bool:
	if event.is_echo():
		return false
	if not action.is_empty():
		return InputMap.has_action(action) and event.is_action(action, true)
	for bound in events:
		if bound != null and bound.is_match(event):
			return true
	return false
