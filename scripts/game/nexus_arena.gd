extends Node3D
## Script principal de MINDOX HUB (Plaza Central Viva y Portales de Juegos).

const PORTAL_ARCH_SCENE := preload("res://assets/environments/hub_world/hub_portal_arch.glb")

const EXTRA_PORTALS := [
	{"name": "Baldosas Celestiales", "pos": Vector3(-13.0, 0.0, -13.0), "rot_y": 0.78, "color": Color(0.24, 0.84, 0.96), "scene": "res://scenes/minigames/sky_tiles/sky_tiles.tscn"},
	{"name": "Caza de Cristales", "pos": Vector3(13.0, 0.0, -13.0), "rot_y": -0.78, "color": Color(0.22, 0.92, 0.56), "scene": "res://scenes/minigames/crystal_dash/crystal_dash.tscn"},
	{"name": "Losas de Runas 3D", "pos": Vector3(-13.0, 0.0, 11.5), "rot_y": 2.35, "color": Color(0.96, 0.74, 0.22), "scene": "res://scenes/minigames/rune_arena/rune_arena.tscn"},
	{"name": "Constructor de Puentes", "pos": Vector3(13.0, 0.0, 11.5), "rot_y": -2.35, "color": Color(0.96, 0.48, 0.26), "scene": "res://scenes/minigames/bridge_rescue/bridge_rescue.tscn"},
	{"name": "Orbes Mágicos", "pos": Vector3(8.5, 0.0, -17.5), "rot_y": -0.35, "color": Color(0.76, 0.36, 0.98), "scene": "res://scenes/minigames/orb_target/orb_target.tscn"},
]

@onready var spawn_point: Marker3D = $SpawnPoint

var _portal_crystals: Array[Node3D] = []


func _ready() -> void:
	_spawn_bridge_colliders()
	_spawn_decor_colliders()
	_upgrade_existing_portals()
	_spawn_new_game_portals()
	_upgrade_interactive_terminals()


func _spawn_decor_colliders() -> void:
	var decor_root := get_node_or_null("HubWorldDecor")
	if decor_root == null:
		return

	var body := StaticBody3D.new()
	body.name = "HubDecorColliders"
	add_child(body)

	var meshes: Array[Node] = []
	_collect_mesh_instances(decor_root, meshes)

	for m in meshes:
		var mi := m as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var n: String = mi.name
		# Suelo principal, plaza central y anillos planos ya tienen colisión o no bloquean.
		if n.begins_with("CelestialIsland") or n.begins_with("CentralPlaza") or n.begins_with("Torus"):
			continue

		var aabb: AABB = mi.global_transform * mi.get_aabb()
		# Ignora decoraciones planas del suelo (flores, tablas), pero SÍ incluye barandales elevados (y >= 0.45).
		var is_rail: bool = aabb.position.y >= 0.45 and aabb.position.y <= 1.2 and aabb.size.y >= 0.06
		if (aabb.size.y < 0.28 and not is_rail) or aabb.position.y > 1.2:
			continue
		# Ignora piezas gigantes por seguridad (evita bloquear la isla entera).
		if maxf(aabb.size.x, aabb.size.z) > 10.0:
			continue

		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = aabb.size
		col.shape = bs
		col.position = aabb.get_center()
		body.add_child(col)


func _collect_mesh_instances(node: Node, out_list: Array[Node]) -> void:
	if node is MeshInstance3D:
		out_list.append(node)
	for child in node.get_children():
		_collect_mesh_instances(child, out_list)


func _upgrade_interactive_terminals() -> void:
	var term_root := get_node_or_null("InteractiveTerminals")
	if term_root == null:
		return
	var colors := {
		"ClueTerminal1": Color(0.22, 0.86, 0.98),
		"TeamDataTerminal1": Color(0.24, 0.92, 0.56),
		"TeamDataTerminal2": Color(0.96, 0.76, 0.22),
		"SabotageNode": Color(0.82, 0.34, 0.98),
	}
	for child in term_root.get_children():
		if not (child is Node3D):
			continue
		var old_mesh := child.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if old_mesh:
			old_mesh.visible = false
		var ped := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.42
		pm.bottom_radius = 0.55
		pm.height = 0.75
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color(0.45, 0.46, 0.50)
		pm.material = pmat
		ped.mesh = pm
		ped.position = Vector3(0, -0.32, 0)
		child.add_child(ped)

		var col_crys: Color = colors.get(child.name, Color(0.24, 0.86, 0.98))
		var crys := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.26
		cm.height = 0.85
		cm.radial_segments = 6
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = col_crys
		cmat.emission_enabled = true
		cmat.emission = col_crys
		cmat.emission_energy_multiplier = 1.3
		cm.material = cmat
		crys.mesh = cm
		crys.position = Vector3(0, 0.55, 0)
		child.add_child(crys)
		_portal_crystals.append(crys)

		# Colisión sólida del pedestal del cristal para que no se pueda atravesar.
		var ped_body := StaticBody3D.new()
		var ped_col := CollisionShape3D.new()
		var ped_shape := CylinderShape3D.new()
		ped_shape.radius = 0.52
		ped_shape.height = 1.0
		ped_col.shape = ped_shape
		ped_col.position = Vector3(0, -0.2, 0)
		ped_body.add_child(ped_col)
		child.add_child(ped_body)


func _spawn_bridge_colliders() -> void:
	# Colisiones bajas ajustadas exactamente a la altura de las tablas de los 4 puentes
	var angles := [0.0, PI * 0.5, PI, PI * 1.5]
	for ang in angles:
		var sb := StaticBody3D.new()
		sb.rotation.y = ang
		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.6, 0.14, 4.2)
		col.shape = bs
		col.position = Vector3(0.0, 0.08, 7.5)
		sb.add_child(col)
		add_child(sb)


func _upgrade_existing_portals() -> void:
	var existing := {
		"PortalNeonRace": {"title": "CARRERA FANTÁSTICA", "color": Color(0.18, 0.78, 0.96)},
		"PortalMindTest": {"title": "PRUEBA MENTAL", "color": Color(0.68, 0.38, 0.96)},
		"PortalCoreHack": {"title": "CIRCUITOS ANTIGUOS", "color": Color(0.96, 0.68, 0.20)},
	}
	var root_portals := get_node_or_null("MinigamePortals")
	if root_portals == null:
		return
	for node_name in existing:
		var pnode := root_portals.get_node_or_null(node_name) as Node3D
		if pnode == null:
			continue
		for old_part in ["ColLeft/MeshInstance3D", "ColRight/MeshInstance3D", "TopBeam"]:
			var m := pnode.get_node_or_null(old_part)
			if m:
				m.visible = false
		_decorate_portal(pnode, existing[node_name]["title"], existing[node_name]["color"])


func _spawn_new_game_portals() -> void:
	var root_portals := get_node_or_null("MinigamePortals")
	if root_portals == null:
		return
	for info in EXTRA_PORTALS:
		var pnode := Node3D.new()
		pnode.position = info["pos"]
		pnode.rotation.y = float(info["rot_y"])
		root_portals.add_child(pnode)
		_decorate_portal(pnode, info["name"], info["color"])

		var area := Area3D.new()
		area.position = Vector3(0, 2.0, 0)
		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(3.4, 3.6, 1.8)
		col.shape = bs
		area.add_child(col)
		var target_scene: String = str(info["scene"])
		area.body_entered.connect(func(body: Node3D) -> void:
			if body is CharacterBody3D:
				get_tree().call_deferred("change_scene_to_file", target_scene)
		)
		pnode.add_child(area)

		# Colisiones sólidas en ambas columnas del arco del portal.
		for side_x in [-2.2, 2.2]:
			var col_body := StaticBody3D.new()
			col_body.position = Vector3(side_x, 2.1, 0.0)
			var col_shape_node := CollisionShape3D.new()
			var col_box := BoxShape3D.new()
			col_box.size = Vector3(0.85, 4.2, 0.85)
			col_shape_node.shape = col_box
			col_body.add_child(col_shape_node)
			pnode.add_child(col_body)


func _decorate_portal(pnode: Node3D, title: String, glow_col: Color) -> void:
	var arch := PORTAL_ARCH_SCENE.instantiate() as Node3D
	if arch:
		pnode.add_child(arch)

	var lbl := Label3D.new()
	lbl.text = title
	lbl.position = Vector3(0, 5.6, 0)
	lbl.font_size = 76
	lbl.pixel_size = 0.012
	lbl.modulate = Color(1.0, 0.96, 0.84, 1.0)
	lbl.outline_modulate = Color(0.08, 0.06, 0.14, 1.0)
	lbl.outline_size = 14
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	pnode.add_child(lbl)

	var crys := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.42
	cm.height = 1.15
	var mat := StandardMaterial3D.new()
	mat.albedo_color = glow_col
	mat.emission_enabled = true
	mat.emission = glow_col
	mat.emission_energy_multiplier = 1.4
	cm.material = mat
	crys.mesh = cm
	crys.position = Vector3(0, 2.3, 0)
	pnode.add_child(crys)
	_portal_crystals.append(crys)


func _process(delta: float) -> void:
	for c in _portal_crystals:
		if is_instance_valid(c):
			c.rotate_y(delta * 1.4)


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
