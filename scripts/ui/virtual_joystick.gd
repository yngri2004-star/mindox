extends Control
## Joystick virtual táctil para desplazamiento en dispositivos Android.

signal direction_changed(direction: Vector2)

@export var max_radius: float = 58.0

@onready var base_ring: Panel = $BaseRing
@onready var knob: Panel = $BaseRing/Knob

var _touch_index: int = -1
var _current_dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	_reset_knob()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			if get_global_rect().has_point(touch.position):
				_touch_index = touch.index
				_update_stick(touch.position)
				get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == _touch_index:
			_touch_index = -1
			_reset_knob()
			get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index:
			_update_stick(drag.position)
			get_viewport().set_input_as_handled()


func _update_stick(screen_pos: Vector2) -> void:
	var center: Vector2 = base_ring.global_position + base_ring.size * 0.5
	var offset: Vector2 = screen_pos - center
	if offset.length() > max_radius:
		offset = offset.normalized() * max_radius

	knob.position = (base_ring.size * 0.5) + offset - (knob.size * 0.5)
	_current_dir = offset / max_radius
	direction_changed.emit(_current_dir)


func _reset_knob() -> void:
	if is_instance_valid(base_ring) and is_instance_valid(knob):
		knob.position = (base_ring.size * 0.5) - (knob.size * 0.5)
	_current_dir = Vector2.ZERO
	direction_changed.emit(Vector2.ZERO)
