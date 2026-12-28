@tool
extends Resource

## 釦の色の組。`.tres` に保存して、釦の `colors` へ割り当てる。
##
## `class_name` は付けない（`gmorn_button_settings.gd` と同じ理由）。使う側は
## `preload` で直に指す。

## 焦点が無く、押せるとき。
@export var normal_color := Color.WHITE
## 焦点がある・指が乗っている・押しているとき。
@export var focused_color := Color.WHITE
## 押せない釦でも焦点を見分けられるよう、色を置き換えず差分を掛ける。
@export var disabled_tint := Color(0.65, 0.65, 0.65, 1.0)
## 焦点の色を、背景と中身（文字・アイコン）で塗り分ける。背景を持つ釦にだけ効き、
## 持たない釦と切ったときは `focused_color` を全体へ掛ける。
@export var split_focus := false
@export var focused_background_color := Color.WHITE
@export var focused_content_color := Color.WHITE

func color_for(highlighted: bool, pressed: bool, is_disabled: bool) -> Color:
	var color := focused_color if highlighted or pressed else normal_color
	return color * disabled_tint if is_disabled else color
