@tool
extends EditorPlugin

const BUTTON_TYPE := "GMornButton"
const BUTTON := preload("gmorn_button.gd")
const AUTOLOAD_NAME := "GMornUI"
const FONT_SIZE_TYPE := "GMornFontSize"
const FONT_SIZE := preload("gmorn_font_size.gd")
const MODAL_TYPE := "GMornUIModal"
const MODAL := preload("gmorn_ui_modal.gd")


func _autoload_path() -> String:
	return get_script().resource_path.get_base_dir().path_join("gmorn_ui.gd")


func _enter_tree() -> void:
	_register_settings()
	add_custom_type(BUTTON_TYPE, "BaseButton", BUTTON, null)
	add_custom_type(FONT_SIZE_TYPE, "Node", FONT_SIZE, null)
	add_custom_type(MODAL_TYPE, "Node", MODAL, null)
	# 既に登録済みなら足さない。毎回足すとエディタの起動ごとに「自動読み込みを追加」の
	# 履歴が（アドオンの数だけ）並ぶ。project.godot に書いてあれば、それで動く。
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		add_autoload_singleton(AUTOLOAD_NAME, _autoload_path())


func _exit_tree() -> void:
	remove_custom_type(BUTTON_TYPE)
	remove_custom_type(FONT_SIZE_TYPE)
	remove_custom_type(MODAL_TYPE)
	remove_autoload_singleton(AUTOLOAD_NAME)


## 文字の大きさの組（gmorn_ui/font_sizes、{名前: px} の辞書）をプロジェクト設定へ登録する。
## 登録が無いと「プロジェクト設定」画面に出ず、戻す印も付く。中身は作品ごとに好きな数だけ書く。
func _register_settings() -> void:
	_register_button_settings()
	var key: String = FONT_SIZE.SETTING
	if not ProjectSettings.has_setting(key):
		ProjectSettings.set_setting(key, FONT_SIZE.DEFAULTS.duplicate())
	ProjectSettings.set_initial_value(key, FONT_SIZE.DEFAULTS.duplicate())
	ProjectSettings.add_property_info({"name": key, "type": TYPE_DICTIONARY})
	ProjectSettings.set_as_basic(key, true)


## 既定値を登録しないと「プロジェクト設定」で全項目に戻す印が付き、どれを変えたか
## 分からない。値は読む側の既定値と同じにする。読む側はこの登録が無くても動く。
func _register_button_settings() -> void:
	for row in [
		["default_colors", "", TYPE_STRING, PROPERTY_HINT_FILE, "*.tres,*.res"],
		["normal_color", Color.WHITE, TYPE_COLOR, PROPERTY_HINT_NONE, ""],
		["highlighted_color", Color(0.8, 0.8, 0.8, 1.0), TYPE_COLOR, PROPERTY_HINT_NONE, ""],
		["pressed_color", Color(0.65, 0.65, 0.65, 1.0), TYPE_COLOR, PROPERTY_HINT_NONE, ""],
		["disabled_color", Color(0.65, 0.65, 0.65, 1.0), TYPE_COLOR, PROPERTY_HINT_NONE, ""],
		["disabled_highlighted_color", Color(0.5, 0.5, 0.5, 1.0), TYPE_COLOR, PROPERTY_HINT_NONE, ""],
		["submit_audio_group", "morn_ui_submit_audio", TYPE_STRING, PROPERTY_HINT_NONE, ""],
	]:
		var key: String = "gmorn_button/" + String(row[0])
		if not ProjectSettings.has_setting(key):
			ProjectSettings.set_setting(key, row[1])
		ProjectSettings.set_initial_value(key, row[1])
		ProjectSettings.add_property_info({
			"name": key, "type": row[2], "hint": row[3], "hint_string": row[4],
		})
		ProjectSettings.set_as_basic(key, true)
