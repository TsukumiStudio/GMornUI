extends RefCounted

const DURATION := 0.5

signal held

var duration := DURATION
var _holding := false
var _generation := 0
var _timer: SceneTreeTimer

func _init(seconds := DURATION) -> void:
	duration = maxf(seconds, 0.0)

func is_holding() -> bool:
	return _holding

func progress() -> float:
	if not _holding or _timer == null or duration <= 0.0:
		return 0.0
	return clampf(1.0 - _timer.time_left / duration, 0.0, 1.0)

func begin(tree: SceneTree) -> void:
	if _holding:
		return
	_holding = true
	_generation += 1
	# await で待つと持ち主が先に消えたとき宙に浮くので、接続で受ける（持ち主と一緒に切れる）。
	_timer = tree.create_timer(duration)
	_timer.timeout.connect(_complete.bind(_generation))

func cancel() -> void:
	if not _holding:
		return
	_holding = false
	_generation += 1
	_timer = null

func _complete(generation: int) -> void:
	if not _holding or generation != _generation:
		return
	_holding = false
	_timer = null
	held.emit()
