@tool
extends BaseButton

## 釦の土台。4つの状態（通常・指乗せ/焦点・押下・押せない）を `modulate` で表し、
## 色は色の組（`colors`、無ければ作品の既定）から、決定音は組（group）から取る。

const SETTINGS := preload("gmorn_button_settings.gd")
const COLORS := preload("gmorn_button_colors.gd")
const SILHOUETTE := preload("gmorn_button_silhouette.gdshader")

## 絵そのものが黒いアイコンに付ける印。焦点のあいだ、輪郭を中身の色で塗る。
const SILHOUETTE_META := &"gmorn_button_silhouette"

## `null` なら何も描かない（見えない釦）。
@export var background_style: StyleBox
@export var play_submit_sound := true
## `gmorn_button_colors.gd` の `.tres`。`null` なら作品の既定（`gmorn_button/default_colors`）。
## 型を絞らないのは、`class_name` を持たない台本ではインスペクタの型の絞り込みが効かないため。
## 色の組でないものを入れたときは既定の色になる。
@export var colors: Resource

static var _settings: RefCounted

## 焦点の色は作品側が入力手段で切り替える。指乗せの色には影響しない。
static var focus_tint_enabled := true
static var _allow_focus_sound := false

var hovered := false
var pressed_state := false
var previous_target_color := Color(-1.0, -1.0, -1.0, -1.0)
## 背景と中身を塗り分けている最中か。
var accented := false
var _accent_style: StyleBox
## 塗る前の値。`[対象, 項目, 塗った値, 元の値]`。
var _painted: Array[Array] = []

## 設定は1回だけ読む。釦は何十個も並ぶので、釦ごとに読むと置くだけで遅くなる。
static func settings() -> RefCounted:
	if _settings == null:
		_settings = SETTINGS.new()
		_settings.load_from_environment()
	return _settings

## 色を実行中に変えたときに呼ぶ。
static func reload_settings() -> void:
	_settings = null

## 釦でない部品（自前のタブなど）も、同じ組から同じ規則で色を出すための口。
## 毎こま呼んでよい。組は共有の参照で、既定は `settings()` が1回だけ読む。
static func tint_color(preset: Resource, highlighted: bool, pressed: bool, is_disabled: bool) -> Color:
	if preset is COLORS:
		return preset.color_for(highlighted, pressed, is_disabled)
	var config := settings()
	var fallback: Object = config.default_colors if config.default_colors != null else config
	return fallback.color_for(highlighted, pressed, is_disabled)

## 画面のすべての釦に一度に効く。塗り直しは各釦の毎こまの `_update_tint()` が拾う。
static func set_focus_tint_enabled(value: bool) -> void:
	focus_tint_enabled = value

static func grab_focus_with_sound(control: Control) -> void:
	_allow_focus_sound = true
	control.grab_focus()
	_allow_focus_sound = false

func _ready() -> void:
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	button_down.connect(_set_pressed.bind(true))
	button_up.connect(_set_pressed.bind(false))
	focus_entered.connect(_update_tint.bind(false))
	focus_exited.connect(_update_tint.bind(false))
	_update_tint(true)
	queue_redraw()

func _draw() -> void:
	if background_style != null:
		draw_style_box(_accent_style if accented else background_style, Rect2(Vector2.ZERO, size))

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _process(_delta: float) -> void:
	_update_tint(false)

func _update_tint(_immediate: bool) -> void:
	var highlighted := hovered or (has_focus() and focus_tint_enabled)
	var split := _split_colors()
	_set_accented(split != null and (highlighted or pressed_state), split)
	var target_color := tint_color(colors, highlighted and split == null, pressed_state and split == null, disabled)
	# 同じ色なら書かない。毎こま `modulate` へ書くと、そのたびに描き直しが走る。
	if target_color == previous_target_color:
		return
	previous_target_color = target_color
	modulate = target_color

## 塗り分ける組。塗り分けない釦なら `null`。
func _split_colors() -> Resource:
	# 独自の材質は背景の色を無視することがあり、塗り分けると焦点の印が消える。
	if background_style == null or material != null or Engine.is_editor_hint():
		return null
	var preset: Resource = colors if colors is COLORS else settings().default_colors
	return preset if preset != null and preset.split_focus else null

func _set_accented(value: bool, preset: Resource) -> void:
	if accented == value:
		return
	accented = value
	if value:
		# `self_modulate` は作品が「選択中」などの色に使うので、背景の絵のほうへ色を付ける。
		_accent_style = _tinted_style(background_style, preset.focused_background_color)
		_paint_content(self, preset.focused_content_color)
	else:
		_restore_content()
	queue_redraw()

static func _tinted_style(style: StyleBox, color: Color) -> StyleBox:
	var tinted: StyleBox = style.duplicate()
	if tinted is StyleBoxTexture:
		tinted.modulate_color *= color
	elif tinted is StyleBoxFlat:
		tinted.bg_color *= color
	return tinted

## 暗い色の文字とアイコンだけを塗る。色付きの絵や、暗い札の上の白い文字はそのまま残す。
func _paint_content(node: Node, color: Color) -> void:
	for child in node.get_children():
		if child is BaseButton:
			continue
		if child is Label and child.label_settings == null and _is_dark(child.get_theme_color("font_color")):
			var path := "theme_override_colors/font_color"
			_paint(child, path, color, child.get(path))
		elif child is TextureRect:
			if child.has_meta(SILHOUETTE_META):
				var silhouette := ShaderMaterial.new()
				silhouette.shader = SILHOUETTE
				silhouette.set_shader_parameter("content_color", color)
				_paint(child, "material", silhouette, child.material)
			for property: String in ["modulate", "self_modulate"]:
				if _is_dark(child.get(property)):
					_paint(child, property, color, child.get(property))
		_paint_content(child, color)

func _paint(target: CanvasItem, property: String, value: Variant, original: Variant) -> void:
	target.set(property, value)
	_painted.append([target, property, value, original])

func _restore_content() -> void:
	for entry in _painted:
		# 塗っている間に作品が色を変えたら、その色を残す。
		if is_instance_valid(entry[0]) and entry[0].get(entry[1]) == entry[2]:
			entry[0].set(entry[1], entry[3])
	_painted.clear()

static func _is_dark(color: Color) -> bool:
	return color.get_luminance() < 0.5

func _set_hovered(value: bool) -> void:
	hovered = value
	_update_tint(false)

func _set_pressed(value: bool) -> void:
	if value and not pressed_state and not disabled and play_submit_sound:
		if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
			var player := get_tree().get_first_node_in_group(settings().submit_audio_group) as AudioStreamPlayer
			if player != null:
				var resolver: Variant = player.get_meta("morn_source_volume_resolver", Callable())
				if resolver is Callable and (resolver as Callable).is_valid():
					player.volume_db = (resolver as Callable).call(player.stream)
				player.play()
	pressed_state = value
	_update_tint(false)

func _play_focus_sound() -> void:
	if not _allow_focus_sound or Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var player := get_tree().get_first_node_in_group("morn_ui_focus_audio") as AudioStreamPlayer
	if player == null:
		return
	var resolver: Variant = player.get_meta("morn_source_volume_resolver", Callable())
	if resolver is Callable and (resolver as Callable).is_valid():
		player.volume_db = (resolver as Callable).call(player.stream)
	player.play()
