extends Control
## Contenedor de controles táctiles para Android (Joystick izquierdo + Saltar + Interactuar).

@onready var joystick: Control = $VirtualJoystick

var _player: Node = null


func _ready() -> void:
	var is_mobile: bool = OS.has_feature("android") or OS.has_feature("ios") or DisplayServer.is_touchscreen_available()
	visible = is_mobile
	joystick.direction_changed.connect(_on_joystick_direction_changed)


func _get_player() -> Node:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	return _player


func _on_joystick_direction_changed(direction: Vector2) -> void:
	var p: Node = _get_player()
	if p != null and p.has_method("set_move_input"):
		p.set_move_input(direction)


func _on_jump_button_pressed() -> void:
	var p: Node = _get_player()
	if p != null and p.has_method("request_jump"):
		p.request_jump()


func _on_interact_button_pressed() -> void:
	var p: Node = _get_player()
	if p != null and p.has_method("trigger_interact"):
		p.trigger_interact()
