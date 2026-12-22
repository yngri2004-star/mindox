extends Node3D
## Script base de NEXUS ARENA.
## Gestiona el punto de aparición inicial y la red de seguridad contra caídas.

@onready var spawn_point: Marker3D = $SpawnPoint


func _on_fall_safety_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.global_position = spawn_point.global_position
		body.velocity = Vector3.ZERO


func _on_neon_race_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", "res://scenes/minigames/neon_race/neon_race.tscn")


func _on_mind_test_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", "res://scenes/minigames/mind_test/mind_test.tscn")


func _on_core_hack_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", "res://scenes/minigames/core_hack/core_hack.tscn")
