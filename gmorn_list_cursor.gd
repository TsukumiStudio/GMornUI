extends RefCounted
## Ordered choices without Control focus. The first direction has priority.
var index := 0
var _previous: RefCounted
var _next: RefCounted

func _init(previous: RefCounted, next: RefCounted) -> void:
	_previous = previous
	_next = next

func reset(selected := 0) -> void:
	index = selected
	_previous.reset()
	_next.reset()

## A blocked edge still consumes the input. Notify on reselect only when requested.
func poll(delta: float, count: int, on_move: Callable, reselect := false) -> bool:
	var step := -1 if _previous.tick(delta) else (1 if _next.tick(delta) else 0)
	if step == 0 or count <= 0:
		return false
	var old := index
	index = clampi(index + step, 0, count - 1)
	if reselect or index != old:
		on_move.call(old, index)
	return true
