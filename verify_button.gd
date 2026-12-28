extends SceneTree

## 4つの状態で色が変わること、色を色の組（釦ごと → 作品の既定 → `ProjectSettings` の5色）
## から取ることを保証する。

const BUTTON_PATH := "res://addons/gmorn_ui/gmorn_button.gd"
const SETTINGS_PATH := "res://addons/gmorn_ui/gmorn_button_settings.gd"
const COLORS_PATH := "res://addons/gmorn_ui/gmorn_button_colors.gd"
const DEFAULT_COLORS_PATH := "user://verify_default_colors.tres"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var script: GDScript = load(BUTTON_PATH)
	var colors_script: GDScript = load(COLORS_PATH)

	# 色は `ProjectSettings` から読む。
	ProjectSettings.set_setting("gmorn_button/highlighted_color", Color(1.0, 0.0, 1.0, 1.0))
	ProjectSettings.set_setting("gmorn_button/pressed_color", "#00ff00")
	script.reload_settings()
	var config: RefCounted = script.settings()
	assert(config.highlighted_color == Color(1.0, 0.0, 1.0, 1.0),
		"指乗せの色が %s" % config.highlighted_color)
	# 文字で書いた色も読める。
	assert(config.pressed_color.is_equal_approx(Color(0.0, 1.0, 0.0, 1.0)),
		"押下の色が %s" % config.pressed_color)

	var button: BaseButton = script.new()
	button.size = Vector2(100.0, 40.0)
	root.add_child(button)
	await process_frame

	# 何もしていなければ通常の色。
	assert(button.modulate == config.normal_color, "通常の色が %s" % button.modulate)

	# 指を乗せると変わる。
	button._set_hovered(true)
	assert(button.modulate == config.highlighted_color, "指乗せで %s" % button.modulate)

	# 押している間はさらに変わる。
	button._set_pressed(true)
	assert(button.modulate == config.pressed_color, "押下で %s" % button.modulate)
	button._set_pressed(false)
	button._set_hovered(false)
	assert(button.modulate == config.normal_color, "戻したのに %s" % button.modulate)

	# 押せないときは沈み、乗せても反応は返す。
	button.disabled = true
	button._update_tint(false)
	assert(button.modulate == config.disabled_color, "押せないときが %s" % button.modulate)
	button._set_hovered(true)
	assert(button.modulate == config.disabled_highlighted_color,
		"押せない釦へ乗せたとき %s" % button.modulate)
	# 押せない釦では音を鳴らさない。
	button._set_pressed(true)
	button.disabled = false
	button._set_hovered(false)
	button._set_pressed(false)

	assert(not button.has_method("_play_ui_sound"), "削除したUI音の再生メソッドが残っている")

	# 釦に組を指せば、その組の色になる。押下は焦点と同じ色。
	var preset: Resource = colors_script.new()
	preset.normal_color = Color(0.9, 0.9, 1.0, 1.0)
	preset.focused_color = Color(1.0, 0.2, 0.8, 1.0)
	preset.disabled_tint = Color(0.5, 0.5, 0.5, 1.0)
	button.colors = preset
	button._update_tint(false)
	assert(button.modulate == preset.normal_color, "組の通常の色が出ない: %s" % button.modulate)
	button._set_hovered(true)
	assert(button.modulate == preset.focused_color, "組の焦点の色が出ない: %s" % button.modulate)
	button._set_hovered(false)
	button._set_pressed(true)
	assert(button.modulate == preset.focused_color, "組の押下が焦点の色にならない: %s" % button.modulate)
	button._set_pressed(false)
	# 押せないときは差分を掛ける。焦点の有無は押せなくても見分けられる。
	button.disabled = true
	button._update_tint(false)
	var dim: Color = button.modulate
	assert(dim == preset.normal_color * preset.disabled_tint, "押せない色が通常×差分でない: %s" % dim)
	button._set_hovered(true)
	var dim_focus: Color = button.modulate
	assert(dim_focus == preset.focused_color * preset.disabled_tint,
		"押せない＋焦点が焦点×差分でない: %s" % dim_focus)
	assert(dim != dim_focus, "押せない釦で焦点の有無が見分けられない")
	button._set_hovered(false)
	button.disabled = false

	# 組でないものを指したときは既定の色へ戻る（壊れて真っ黒などにならない）。
	button.colors = Resource.new()
	button._update_tint(false)
	assert(button.modulate == config.normal_color, "組でないものを指して色が崩れた: %s" % button.modulate)

	# `colors` が `null` の釦は作品の既定の組を使う。
	var defaults: Resource = colors_script.new()
	defaults.focused_color = Color(0.0, 0.5, 1.0, 1.0)
	assert(ResourceSaver.save(defaults, DEFAULT_COLORS_PATH) == OK, "既定の組を保存できない")
	ProjectSettings.set_setting("gmorn_button/default_colors", DEFAULT_COLORS_PATH)
	script.reload_settings()
	button.colors = null
	button._set_hovered(true)
	assert(button.modulate == defaults.focused_color, "既定の組が効かない: %s" % button.modulate)
	button._set_hovered(false)
	# 釦でない部品も同じ口から同じ色を引ける。
	assert(script.tint_color(null, true, false, true) == defaults.focused_color * defaults.disabled_tint,
		"tint_color が既定の組を使わない")
	assert(script.tint_color(preset, false, false, false) == preset.normal_color,
		"tint_color が指した組を使わない")
	ProjectSettings.set_setting("gmorn_button/default_colors", "")
	script.reload_settings()

	_verify_split(script, colors_script)

	assert(not button.has_method("pulse") and not "beat_scale_enabled" in button, "釦に拍動の操作が残っている")

	print("色=通常%s 指乗せ%s 押下%s" % [
		config.normal_color, config.highlighted_color, config.pressed_color])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DEFAULT_COLORS_PATH))
	if not await _verify_hold():
		push_error("Hold completion, cancellation, or repeated begin failed")
		quit(1)
		return
	print("GMORN BUTTON VERIFY: PASS")
	quit(0)


## 背景と中身を塗り分ける組。外したら元の色へ戻る。
func _verify_split(script: GDScript, colors_script: GDScript) -> void:
	var preset: Resource = colors_script.new()
	preset.focused_color = Color(1.0, 0.6, 0.9)
	preset.split_focus = true
	preset.focused_background_color = Color(1.0, 0.2, 0.8)
	var button: BaseButton = script.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	button.background_style = style
	button.colors = preset
	button.self_modulate = Color.GREEN
	var ink := Color(0.1, 0.05, 0.1)
	var dark := Label.new()
	dark.add_theme_color_override("font_color", ink)
	var light := Label.new()
	light.add_theme_color_override("font_color", Color.YELLOW)
	var icon := TextureRect.new()
	icon.modulate = Color(0.0, 0.0, 0.0, 0.7)
	var picture := TextureRect.new()
	var black := TextureRect.new()
	black.set_meta(script.SILHOUETTE_META, true)
	for child: Control in [dark, light, icon, picture, black]:
		button.add_child(child)
	root.add_child(button)
	button._set_hovered(true)
	assert(button.accented and button.modulate == Color.WHITE, "塗り分ける釦の全体に色が掛かった: %s" % button.modulate)
	assert(button._accent_style.bg_color == preset.focused_background_color and style.bg_color == Color.WHITE,
		"背景に焦点の色が付かない、または共有の背景を書き換えた")
	assert(dark.get_theme_color("font_color") == Color.WHITE and icon.modulate == Color.WHITE and black.material != null,
		"暗い文字かアイコンが中身の色にならない")
	assert(light.get_theme_color("font_color") == Color.YELLOW and picture.modulate == Color.WHITE and picture.material == null,
		"色付きの中身まで塗った")
	assert(button.self_modulate == Color.GREEN, "作品が使う self_modulate を書き換えた")
	button.disabled = true
	button._update_tint(false)
	assert(button.accented and button.modulate == preset.disabled_tint, "押せない釦で焦点か減光が消える")
	button.disabled = false
	button._set_hovered(false)
	assert(not button.accented and dark.get_theme_color("font_color") == ink and icon.modulate == Color(0.0, 0.0, 0.0, 0.7)
		and black.material == null, "指を外しても中身の色が戻らない")
	# 塗っている間に作品が変えた色は残す。
	button._set_hovered(true)
	dark.add_theme_color_override("font_color", Color.RED)
	button._set_hovered(false)
	assert(dark.get_theme_color("font_color") == Color.RED, "作品が変えた色を古い色で上書きした")
	# 背景の無い釦と、塗り分けを切った組は全体へ掛ける。
	button.background_style = null
	button._set_hovered(true)
	assert(not button.accented and button.modulate == preset.focused_color, "背景の無い釦で焦点の色が出ない")
	button._set_hovered(false)
	button.background_style = style
	preset.split_focus = false
	button._set_hovered(true)
	assert(not button.accented and button.modulate == preset.focused_color, "塗り分けを切っても全体の色へ戻らない")
	button.free()

func _verify_hold() -> bool:
	var hold = preload("res://addons/gmorn_ui/gmorn_hold_press.gd").new(10.0)
	var completions := [0]
	hold.held.connect(func() -> void: completions[0] += 1)
	hold.begin(self)
	var timer: SceneTreeTimer = hold._timer
	hold.begin(self)
	if hold._timer != timer or not hold.is_holding():
		return false
	hold.cancel()
	hold.duration = 10.0
	hold.begin(self)
	timer.timeout.emit()
	hold._timer.time_left = 5.0
	if not hold.is_holding() or completions[0] != 0 or hold.progress() <= 0.0:
		return false
	hold._timer.timeout.emit()
	return completions[0] == 1 and not hold.is_holding() and hold.progress() == 0.0
