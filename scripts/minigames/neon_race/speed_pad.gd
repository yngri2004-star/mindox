extends Area3D
## Zona de velocidad neón: otorga un impulso temporal al jugador que la pisa.

@export var boost_multiplier: float = 1.75
@export var boost_duration: float = 2.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("apply_speed_boost"):
		body.apply_speed_boost(boost_multiplier, boost_duration)
