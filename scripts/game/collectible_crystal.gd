extends Area3D
## Cristal celestial recolectable en equipo durante la expedición.

signal collected(crystal_id: String)

@export var crystal_id: String = "crystal_1"

var _is_collected: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if not _is_collected:
		rotate_y(delta * 1.5)


func _on_body_entered(body: Node3D) -> void:
	if _is_collected:
		return
	if body is CharacterBody3D:
		mark_collected()
		AudioManager.play_sfx("collect")
		collected.emit(crystal_id)
		NakamaManager.send_expedition_event("crystal", crystal_id)


func mark_collected() -> bool:
	if _is_collected:
		return false
	_is_collected = true
	visible = false
	set_deferred("monitoring", false)
	return true
