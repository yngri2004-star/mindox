extends AnimatableBody3D
## Plataforma móvil que oscila suavemente entre su origen y un desplazamiento.

@export var move_offset: Vector3 = Vector3(6.0, 0.0, 0.0)
@export var speed: float = 1.6

var _start_position: Vector3
var _elapsed: float = 0.0


func _ready() -> void:
	_start_position = global_position


func _physics_process(delta: float) -> void:
	_elapsed += delta * speed
	var t: float = (sin(_elapsed) + 1.0) * 0.5
	global_position = _start_position.lerp(_start_position + move_offset, t)
