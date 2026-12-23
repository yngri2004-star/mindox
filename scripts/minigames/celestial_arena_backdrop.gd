class_name CelestialArenaBackdrop
extends RefCounted
## Añade montañas, islas lejanas y nubes celestiales a los minijuegos para evitar el cielo vacío.

const MOUNTAINS := preload("res://assets/environments/celestial_world/distant_mountain_range.glb")
const ISLAND_A := preload("res://assets/environments/celestial_world/celestial_island_far_a.glb")
const ISLAND_B := preload("res://assets/environments/celestial_world/celestial_island_far_b.glb")
const ISLAND_C := preload("res://assets/environments/celestial_world/celestial_island_far_c.glb")
const CLOUD := preload("res://assets/environments/celestial_world/celestial_cloud_a.glb")


static func attach_to(parent: Node3D) -> void:
	if parent == null or parent.has_node("CelestialBackdrop"):
		return
	var root := Node3D.new()
	root.name = "CelestialBackdrop"
	parent.add_child(root)

	_add(root, MOUNTAINS, Vector3(0, -10.0, -52.0), 0.0, Vector3.ONE * 1.35)
	_add(root, MOUNTAINS, Vector3(0, -11.0, 56.0), PI, Vector3.ONE * 1.35)
	_add(root, MOUNTAINS, Vector3(-52.0, -11.0, -6.0), PI * 0.5, Vector3.ONE * 1.25)
	_add(root, MOUNTAINS, Vector3(52.0, -11.0, -6.0), -PI * 0.5, Vector3.ONE * 1.25)

	_add(root, ISLAND_A, Vector3(30.0, 2.0, -28.0), 0.4, Vector3.ONE * 1.4)
	_add(root, ISLAND_B, Vector3(-32.0, 1.5, -24.0), -0.3, Vector3.ONE * 1.45)
	_add(root, ISLAND_C, Vector3(28.0, -3.5, 22.0), 1.1, Vector3.ONE * 1.3)

	_add(root, CLOUD, Vector3(-16.0, 9.0, -26.0), 0.2, Vector3(2.4, 1.7, 2.0))
	_add(root, CLOUD, Vector3(18.0, 10.0, -30.0), -0.2, Vector3(2.6, 1.8, 2.2))
	_add(root, CLOUD, Vector3(0.0, 12.0, -40.0), 0.0, Vector3(3.0, 1.9, 2.4))


static func _add(root: Node3D, scene: PackedScene, pos: Vector3, rot_y: float, sc: Vector3) -> void:
	if scene == null:
		return
	var inst := scene.instantiate() as Node3D
	if inst == null:
		return
	inst.position = pos
	inst.rotation.y = rot_y
	inst.scale = sc
	root.add_child(inst)
