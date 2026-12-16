extends Control

signal vector_changed(value: Vector2)

var _finger_id: int = -1
var _stick: Vector2 = Vector2.ZERO
var _mouse_down: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger_id == -1:
			_finger_id = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == _finger_id:
			_finger_id = -1
			_set_stick(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == _finger_id:
		_update_stick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_down = event.pressed
		if _mouse_down:
			_update_stick(event.position)
		else:
			_set_stick(Vector2.ZERO)
	elif event is InputEventMouseMotion and _mouse_down:
		_update_stick(event.position)

func _update_stick(position: Vector2) -> void:
	var center := size * 0.5
	var offset := position - center
	var max_radius := minf(size.x, size.y) * 0.34
	if offset.length() > max_radius:
		offset = offset.normalized() * max_radius
	_set_stick(offset / max_radius)

func _set_stick(value: Vector2) -> void:
	_stick = value.limit_length(1.0)
	vector_changed.emit(_stick)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var outer := minf(size.x, size.y) * 0.42
	var inner := minf(size.x, size.y) * 0.19
	draw_circle(center, outer, Color(0.04, 0.07, 0.10, 0.42))
	draw_arc(center, outer, 0.0, TAU, 48, Color(0.75, 0.86, 0.93, 0.75), 2.0)
	draw_circle(center + _stick * outer * 0.62, inner, Color(0.15, 0.70, 0.88, 0.78))
	draw_arc(center + _stick * outer * 0.62, inner, 0.0, TAU, 36, Color(0.88, 0.97, 1.0, 0.9), 2.0)
