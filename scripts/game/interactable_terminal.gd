extends Area3D
## Terminal o nodo interactivo reutilizable en NEXUS ARENA para pistas y misiones secretas.

@export_enum("CLUE", "TEAM_DATA", "INFILTRATOR_NODE") var terminal_type: String = "CLUE"
@export var clue_id: String = "clue_1"
@export var clue_message: String = "Pista: Alguien manipuló los registros del núcleo."
@export var prompt_text: String = "Presiona [E] para analizar terminal"

var _used: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if not _used and body.has_method("set_interactable"):
		body.set_interactable(self)


func _on_body_exited(body: Node3D) -> void:
	if body.has_method("clear_interactable"):
		body.clear_interactable(self)


func get_prompt() -> String:
	return prompt_text


func interact() -> void:
	if _used:
		return
	_used = true
	AudioManager.play_sfx("collect")

	match terminal_type:
		"CLUE":
			MissionManager.register_clue(clue_id, clue_message)
		"TEAM_DATA":
			MissionManager.advance_secret_mission("ALIADO")
		"INFILTRATOR_NODE":
			MissionManager.advance_secret_mission("INFILTRADO")

	var mesh := get_node_or_null("MeshInstance3D") as MeshInstance3D
	if mesh:
		mesh.scale = Vector3(0.7, 0.7, 0.7)
