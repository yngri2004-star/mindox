extends Node3D
## Gestor principal de CARRERA DE OTOÑO (antes NEON RACE).
## Paisaje otoñal, troncos, setas trampolín, monedas, temporizador y podio
## multijugador (solo se activa cuando hay más de 1 jugador en la sala Nakama).

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $GameHud
@onready var start_point: Marker3D = $StartPoint
@onready var countdown_label: Label = $RaceUI/CountdownLabel
@onready var result_panel: PanelContainer = $RaceUI/ResultPanel
@onready var result_details: Label = $RaceUI/ResultPanel/Layout/DetailsLabel
@onready var sun_light: DirectionalLight3D = get_node_or_null("DirectionalLight3D")

var _current_checkpoint: Vector3
var _race_started: bool = false
var _race_finished: bool = false
var _countdown: float = 3.0
var _time_left: float = 180.0
var _coins_found: int = 0
var _best_time: float = 0.0
var _is_multiplayer: bool = false
var _first_winner_name: String = ""
var _spinning_coins: Array[Node3D] = []
var _spin_bars: Array[Node3D] = []
var _sliding_logs: Array[Dictionary] = []
var _river_logs: Array[Dictionary] = []
var _has_golden_flag: bool = false
var _flag_node: Node3D = null
var _escape_active: bool = false
var _chasers: Array[Node3D] = []
var _escape_obstacles: Array[Node3D] = []
var _player_lantern: OmniLight3D = null
var _ramp_barrier: StaticBody3D = null
var _escape_grace_timer: float = 0.0
var _eye_guardian: Node3D = null
var _eye_rings: Array[MeshInstance3D] = []
var _anomaly_triggered: bool = false
var _flag_warn_layer: CanvasLayer = null
var _flag_warn_sub: Label = null
var _flag_warn_timer: float = 0.0
var _flag_warn_active: bool = false
var _course_time: float = 0.0
var _coin_combo: int = 0
var _coin_combo_timer: float = 0.0
var _summit_claimed_by: String = ""
var _podium_results: Array[Dictionary] = []
var _progress_layer: CanvasLayer = null
var _progress_fill: ColorRect = null
var _progress_dot: ColorRect = null
var _progress_flag_lbl: Label = null
var _progress_combo_lbl: Label = null
var _progress_best_lbl: Label = null
var _windmill_sails: Array[Node3D] = []
var _sky_lanterns: Array[Dictionary] = []
var _pendulum_logs: Array[Dictionary] = []


func _ready() -> void:
	_current_checkpoint = start_point.global_position
	result_panel.visible = false
	hud.timer_running = false
	hud.set_objective("Prepárate · Carrera de Otoño")
	player.can_move = false
	countdown_label.visible = true

	var nm := get_node_or_null("/root/NakamaManager")
	_is_multiplayer = (nm != null and not nm.current_match_id.is_empty() and nm.players_in_match.size() > 1)
	if nm and nm.has_signal("expedition_event_received"):
		if not nm.expedition_event_received.is_connected(_on_net_event):
			nm.expedition_event_received.connect(_on_net_event)

	_build_distant_autumn_horizon()
	_build_autumn_theme()
	_build_autumn_valley_ground()
	_upgrade_track_surface()
	_upgrade_floating_pads()
	_upgrade_obstacles_to_logs()
	_upgrade_speed_pads()
	_upgrade_laser_hazards()
	_extend_course_and_obstacles()
	_build_river_and_maple_mountain()
	_build_final_descent_scenery()
	_upgrade_finish_arch()
	_build_risk_reward_route()
	_build_autumn_slide_challenges()
	_build_final_gauntlet_before_finish()
	_build_extended_maple_valley()
	_build_rich_autumn_landmarks()
	_spawn_autumn_coins()
	_spawn_mushroom_trampolines()
	_spawn_falling_leaves()
	_build_progress_bar_ui()


func _build_distant_autumn_horizon() -> void:
	# Montañas, islas y nubes colocadas LEJOS de la pista extendida (z = +4 → -246)
	# para que NUNCA atraviesen las plataformas ni las terrazas.
	var bg := Node3D.new()
	bg.name = "AutumnHorizon"
	add_child(bg)

	var mtn_sc := load("res://assets/environments/celestial_world/distant_mountain_range.glb") as PackedScene
	var isl_a := load("res://assets/environments/celestial_world/celestial_island_far_a.glb") as PackedScene
	var isl_b := load("res://assets/environments/celestial_world/celestial_island_far_b.glb") as PackedScene
	var cloud_sc := load("res://assets/environments/celestial_world/celestial_cloud_a.glb") as PackedScene

	if mtn_sc:
		for cfg in [
			{"pos": Vector3(0, -18.0, -420.0), "ry": 0.0, "sc": 2.6},
			{"pos": Vector3(-135.0, -18.0, -160.0), "ry": PI * 0.5, "sc": 2.4},
			{"pos": Vector3(135.0, -18.0, -160.0), "ry": -PI * 0.5, "sc": 2.4},
			{"pos": Vector3(0, -18.0, 95.0), "ry": PI, "sc": 2.0},
		]:
			var m := mtn_sc.instantiate() as Node3D
			m.position = cfg["pos"]
			m.rotation.y = float(cfg["ry"])
			m.scale = Vector3.ONE * float(cfg["sc"])
			bg.add_child(m)

	if isl_a:
		var ia := isl_a.instantiate() as Node3D
		ia.position = Vector3(48.0, 10.0, -110.0)
		ia.scale = Vector3.ONE * 1.9
		bg.add_child(ia)
	if isl_b:
		var ib := isl_b.instantiate() as Node3D
		ib.position = Vector3(-52.0, 12.0, -165.0)
		ib.scale = Vector3.ONE * 2.0
		bg.add_child(ib)
	if cloud_sc:
		for cp in [
			Vector3(-34.0, 22.0, -80.0),
			Vector3(38.0, 24.0, -140.0),
			Vector3(-28.0, 28.0, -210.0),
			Vector3(24.0, 20.0, -270.0),
		]:
			var c := cloud_sc.instantiate() as Node3D
			c.position = cp
			c.scale = Vector3(3.4, 2.2, 2.8)
			bg.add_child(c)


func _build_autumn_theme() -> void:
	if is_instance_valid(sun_light):
		sun_light.light_color = Color(1.0, 0.80, 0.56, 1.0)
		sun_light.light_energy = 1.35

	var deco := Node3D.new()
	deco.name = "AutumnScenery"
	add_child(deco)

	var mat_trunk := StandardMaterial3D.new()
	mat_trunk.albedo_color = Color(0.32, 0.20, 0.12)
	mat_trunk.roughness = 0.88

	var leaf_cols := [
		Color(0.88, 0.42, 0.12), # Naranja calabaza
		Color(0.76, 0.18, 0.14), # Rojo arce
		Color(0.92, 0.68, 0.14), # Amarillo dorado
	]
	var leaf_mats: Array[StandardMaterial3D] = []
	for c in leaf_cols:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.78
		leaf_mats.append(m)

	var mat_post := StandardMaterial3D.new()
	mat_post.albedo_color = Color(0.28, 0.19, 0.12)
	var mat_lamp := StandardMaterial3D.new()
	mat_lamp.albedo_color = Color(1.0, 0.82, 0.34)
	mat_lamp.emission_enabled = true
	mat_lamp.emission = Color(1.0, 0.74, 0.22)
	mat_lamp.emission_energy_multiplier = 1.8

	var mat_rock_base := StandardMaterial3D.new()
	mat_rock_base.albedo_color = Color(0.38, 0.28, 0.20)
	mat_rock_base.roughness = 0.92
	var mat_mound := StandardMaterial3D.new()
	mat_mound.albedo_color = Color(0.62, 0.36, 0.16)
	mat_mound.roughness = 0.90

	for idx in range(12):
		var z := 4.0 - float(idx) * 7.5
		for side in [-1.0, 1.0]:
			var in_pads_zone := (z <= -16.0 and z >= -54.0)
			var tx: float = side * (7.8 if in_pads_zone else 6.4)
			var tree := Node3D.new()
			tree.position = Vector3(tx, -0.2, z)

			# Base de colina rocosa/otoñal para que el árbol NUNCA flote en el aire
			var mound := MeshInstance3D.new()
			var mm := CylinderMesh.new()
			mm.top_radius = 1.95
			mm.bottom_radius = 0.9
			mm.height = 14.2
			mm.radial_segments = 9
			mm.material = mat_rock_base
			mound.mesh = mm
			mound.position.y = -7.05
			tree.add_child(mound)

			var cap_mound := MeshInstance3D.new()
			var cm_m := SphereMesh.new()
			cm_m.radius = 2.05
			cm_m.height = 1.25
			cm_m.radial_segments = 10
			cm_m.rings = 5
			cm_m.material = mat_mound
			cap_mound.mesh = cm_m
			cap_mound.position.y = -0.18
			tree.add_child(cap_mound)

			var trunk := MeshInstance3D.new()
			var trm := CylinderMesh.new()
			trm.top_radius = 0.22
			trm.bottom_radius = 0.38
			trm.height = 3.2
			trm.radial_segments = 7
			trm.material = mat_trunk
			trunk.mesh = trm
			trunk.position.y = 1.4
			tree.add_child(trunk)

			var lm: StandardMaterial3D = leaf_mats[(idx + (0 if side < 0 else 1)) % 3]
			for blob in [Vector3(0, 3.2, 0), Vector3(0.55, 2.75, 0.3), Vector3(-0.5, 2.8, -0.25)]:
				var l := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = 1.25 if blob.y > 3.0 else 0.88
				sm.height = sm.radius * 1.7
				sm.radial_segments = 8
				sm.rings = 5
				sm.material = lm
				l.mesh = sm
				l.position = blob
				tree.add_child(l)
			deco.add_child(tree)

			# Farolas otoñales solo donde existe pista sólida (evita farolas flotando sobre el vacío)
			if idx % 2 == 0 and (z > -16.0 or z < -72.0):
				var post := MeshInstance3D.new()
				var pm := CylinderMesh.new()
				pm.top_radius = 0.12
				pm.bottom_radius = 0.16
				pm.height = 1.9
				pm.material = mat_post
				post.mesh = pm
				post.position = Vector3(side * 4.2, 0.9, z)
				deco.add_child(post)

				var orb := MeshInstance3D.new()
				var om := SphereMesh.new()
				om.radius = 0.22
				om.height = 0.44
				om.material = mat_lamp
				orb.mesh = om
				orb.position = Vector3(side * 4.2, 2.0, z)
				deco.add_child(orb)

	# Letrero META elevado y visible (al final de la Gran Expedición de Otoño)
	var meta_lbl := Label3D.new()
	meta_lbl.text = "★  META FINAL DE OTOÑO  ★"
	meta_lbl.position = Vector3(0.0, 5.2, -352.0)
	meta_lbl.font_size = 86
	meta_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	meta_lbl.modulate = Color(1.0, 0.94, 0.72)
	meta_lbl.outline_modulate = Color(0.16, 0.08, 0.04)
	meta_lbl.outline_size = 16
	deco.add_child(meta_lbl)


func _build_autumn_valley_ground() -> void:
	# Gran valle otoñal debajo de la pista para eliminar el vacío y dar sensación de mapa amplio
	var valley := Node3D.new()
	valley.name = "AutumnValley"
	add_child(valley)

	var mat_floor := StandardMaterial3D.new()
	mat_floor.albedo_color = Color(0.56, 0.34, 0.16)
	mat_floor.roughness = 0.94

	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(260.0, 460.0)
	pm.material = mat_floor
	ground.mesh = pm
	ground.position = Vector3(0.0, -14.0, -165.0)
	valley.add_child(ground)

	# Colinas cálidas escalonadas a los lados del valle
	var hill_cols := [
		Color(0.68, 0.38, 0.16),
		Color(0.58, 0.26, 0.16),
		Color(0.74, 0.50, 0.18),
	]
	for i in range(10):
		var side := -1.0 if i % 2 == 0 else 1.0
		var hill := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 16.0 + float(i % 3) * 6.0
		hm.height = 14.0 + float(i % 2) * 5.0
		hm.radial_segments = 14
		hm.rings = 6
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = hill_cols[i % hill_cols.size()]
		hmat.roughness = 0.92
		hm.material = hmat
		hill.mesh = hm
		hill.position = Vector3(side * (32.0 + float(i % 3) * 10.0), -11.5, 10.0 - float(i) * 14.0)
		valley.add_child(hill)

	# Segunda hilera lejana de árboles otoñales para bosque amplio
	var mat_trunk := StandardMaterial3D.new()
	mat_trunk.albedo_color = Color(0.28, 0.18, 0.10)
	var leaf_cols := [Color(0.86, 0.36, 0.10), Color(0.72, 0.16, 0.14), Color(0.92, 0.64, 0.12)]
	for i in range(14):
		var z := 12.0 - float(i) * 8.0
		for side in [-1.0, 1.0]:
			var tx: float = side * (14.5 + float((i * 3) % 7))
			# Tronco largo anclado directamente hasta el suelo del valle (y = -14.0)
			var tr := MeshInstance3D.new()
			var trm := CylinderMesh.new()
			trm.top_radius = 0.34
			trm.bottom_radius = 0.62
			trm.height = 15.0
			trm.radial_segments = 7
			trm.material = mat_trunk
			tr.mesh = trm
			tr.position = Vector3(tx, -6.8, z)
			valley.add_child(tr)

			var crown := MeshInstance3D.new()
			var cm := SphereMesh.new()
			cm.radius = 2.6 + float(i % 3) * 0.55
			cm.height = cm.radius * 1.55
			cm.radial_segments = 7
			cm.rings = 4
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = leaf_cols[(i + (0 if side < 0 else 1)) % 3]
			cmat.roughness = 0.84
			cm.material = cmat
			crown.mesh = cm
			crown.position = Vector3(tx, 0.2, z)
			valley.add_child(crown)


func _upgrade_track_surface() -> void:
	# Reemplaza el color verde plano de la pista por sendero dorado de tierra/piedra + bordes de madera y vallas bajas
	var mat_path := StandardMaterial3D.new()
	mat_path.albedo_color = Color(0.68, 0.52, 0.34)
	mat_path.roughness = 0.86
	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.38, 0.22, 0.12)
	mat_wood.roughness = 0.82

	var mat_stone := StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.76, 0.58, 0.36)
	mat_stone.roughness = 0.86
	var mat_cliff := StandardMaterial3D.new()
	mat_cliff.albedo_color = Color(0.36, 0.26, 0.19)
	mat_cliff.roughness = 0.92
	var mat_bush := StandardMaterial3D.new()
	mat_bush.albedo_color = Color(0.76, 0.38, 0.14)
	mat_bush.roughness = 0.85

	for child in get_children():
		if child.name.begins_with("TrackSection") and child is StaticBody3D:
			var mi := child.get_node_or_null("MeshInstance3D") as MeshInstance3D
			if mi:
				mi.material_override = mat_path

			# Base rocosa cónica/orgánica bajo el tramo para que no parezca una tabla flotando
			for cz in [-8.0, 0.0, 8.0]:
				var rock_under := MeshInstance3D.new()
				var rum := CylinderMesh.new()
				rum.top_radius = 4.8
				rum.bottom_radius = 2.6
				rum.height = 13.5
				rum.radial_segments = 10
				rum.material = mat_cliff
				rock_under.mesh = rum
				rock_under.position = Vector3(0.0, -7.2, cz)
				child.add_child(rock_under)

			# Piedras planas irregulares a lo largo del sendero (rompe la superficie lisa)
			for sz_i in range(9):
				var pz := -10.0 + float(sz_i) * 2.5
				var px := sin(float(sz_i) * 1.7) * 1.35
				var stone := MeshInstance3D.new()
				var sm := CylinderMesh.new()
				sm.top_radius = 0.78 + float(sz_i % 2) * 0.22
				sm.bottom_radius = sm.top_radius * 1.12
				sm.height = 0.06
				sm.radial_segments = 12
				sm.material = mat_stone
				stone.mesh = sm
				stone.position = Vector3(px, 0.505, pz)
				child.add_child(stone)

			# Bordes laterales de madera, vallas bajas y arbustos redondeados
			var z_len := 24.0
			for side in [-1.0, 1.0]:
				var curb := MeshInstance3D.new()
				var cbm := BoxMesh.new()
				cbm.size = Vector3(0.45, 0.36, z_len)
				cbm.material = mat_wood
				curb.mesh = cbm
				curb.position = Vector3(side * 4.05, 0.58, 0.0)
				child.add_child(curb)

				var rail := MeshInstance3D.new()
				var rbm := BoxMesh.new()
				rbm.size = Vector3(0.16, 0.14, z_len)
				rbm.material = mat_wood
				rail.mesh = rbm
				rail.position = Vector3(side * 4.1, 1.15, 0.0)
				child.add_child(rail)

				for bz in [-9.0, -3.0, 3.0, 9.0]:
					var bush := MeshInstance3D.new()
					var bsm := SphereMesh.new()
					bsm.radius = 0.72
					bsm.height = 0.92
					bsm.radial_segments = 8
					bsm.rings = 4
					bsm.material = mat_bush
					bush.mesh = bsm
					bush.position = Vector3(side * 4.55, 0.55, bz)
					child.add_child(bush)

				for pz in [-10.0, -5.0, 0.0, 5.0, 10.0]:
					var post := MeshInstance3D.new()
					var pbm := BoxMesh.new()
					pbm.size = Vector3(0.24, 0.88, 0.24)
					pbm.material = mat_wood
					post.mesh = pbm
					post.position = Vector3(side * 4.1, 0.85, pz)
					child.add_child(post)


func _upgrade_floating_pads() -> void:
	# Reemplaza las cajas amarillas/grises flotantes (JumpPad, Checkpoint, MovingPlatform)
	# por medallones circulares de piedra/madera con borde dorado y base rocosa hasta el valle.
	var mat_stone := StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.62, 0.48, 0.34)
	mat_stone.roughness = 0.84
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.92, 0.70, 0.24)
	mat_gold.metallic = 0.72
	mat_gold.roughness = 0.28
	var mat_rock := StandardMaterial3D.new()
	mat_rock.albedo_color = Color(0.36, 0.26, 0.19)
	mat_rock.roughness = 0.92

	for child in get_children():
		var is_jump := child.name.begins_with("JumpPad")
		var is_cp := child.name.begins_with("Checkpoint") and child is StaticBody3D
		var is_mov := child.name.begins_with("MovingPlatform")
		if not (is_jump or is_cp or is_mov):
			continue
		var old_mi := child.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if old_mi:
			old_mi.visible = false
		var trim := child.get_node_or_null("Trim") as MeshInstance3D
		if trim:
			trim.visible = false

		var rad := 3.4 if is_cp else (2.5 if is_jump else 2.1)
		var old_col := child.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if old_col:
			var cshape := CylinderShape3D.new()
			cshape.radius = rad + 0.08
			cshape.height = 0.78
			old_col.shape = cshape
		var top_mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = rad
		cm.bottom_radius = rad * 0.90
		cm.height = 0.75
		cm.radial_segments = 16
		cm.material = mat_stone
		top_mi.mesh = cm
		child.add_child(top_mi)

		var rim := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = rad - 0.18
		tm.outer_radius = rad + 0.08
		tm.rings = 24
		tm.ring_segments = 6
		tm.material = mat_gold
		rim.mesh = tm
		rim.position.y = 0.34
		child.add_child(rim)

		# Anillo interior grabado para romper la superficie lisa del disco
		var inlay := MeshInstance3D.new()
		var itm := TorusMesh.new()
		itm.inner_radius = rad * 0.50
		itm.outer_radius = rad * 0.57
		itm.rings = 20
		itm.ring_segments = 6
		itm.material = mat_gold
		inlay.mesh = itm
		inlay.position.y = 0.375
		child.add_child(inlay)

		# Columna/base rocosa hacia el valle en plataformas fijas (cero plataformas en el aire)
		if is_jump or is_cp:
			var base := MeshInstance3D.new()
			var bm := CylinderMesh.new()
			bm.top_radius = rad * 0.80
			bm.bottom_radius = rad * 0.42
			bm.height = 14.5
			bm.radial_segments = 10
			bm.material = mat_rock
			base.mesh = bm
			base.position.y = -7.4
			child.add_child(base)


func _upgrade_obstacles_to_logs() -> void:
	# Reemplaza las cajas grises por troncos de madera otoñales conservando la colisión
	var mat_log := StandardMaterial3D.new()
	mat_log.albedo_color = Color(0.42, 0.25, 0.14)
	mat_log.roughness = 0.85
	var mat_ring := StandardMaterial3D.new()
	mat_ring.albedo_color = Color(0.86, 0.64, 0.22)
	mat_ring.metallic = 0.6

	for obs_name in ["ObstacleLeft", "ObstacleRight"]:
		var obs := get_node_or_null(obs_name) as Node3D
		if obs == null:
			continue
		var old_m := obs.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if old_m:
			old_m.visible = false
		var log_mesh := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.62
		cm.bottom_radius = 0.62
		cm.height = 2.85
		cm.radial_segments = 10
		cm.material = mat_log
		log_mesh.mesh = cm
		log_mesh.rotation.z = PI * 0.5
		obs.add_child(log_mesh)

		for sx in [-1.05, 1.05]:
			var band := MeshInstance3D.new()
			var bm := CylinderMesh.new()
			bm.top_radius = 0.65
			bm.bottom_radius = 0.65
			bm.height = 0.18
			bm.radial_segments = 12
			bm.material = mat_ring
			band.mesh = bm
			band.rotation.z = PI * 0.5
			band.position.x = sx
			obs.add_child(band)
		var mat_cut := StandardMaterial3D.new()
		mat_cut.albedo_color = Color(0.84, 0.68, 0.44)
		mat_cut.roughness = 0.82
		for end_x in [-1.43, 1.43]:
			var cap_end := MeshInstance3D.new()
			var cem := CylinderMesh.new()
			cem.top_radius = 0.54
			cem.bottom_radius = 0.54
			cem.height = 0.04
			cem.radial_segments = 12
			cem.material = mat_cut
			cap_end.mesh = cem
			cap_end.rotation.z = PI * 0.5
			cap_end.position.x = end_x
			obs.add_child(cap_end)


func _upgrade_speed_pads() -> void:
	# Convierte las placas amarillas planas (SpeedPad1/2) en tapetes de turbo con marco de madera y flechas luminosas
	var mat_base := StandardMaterial3D.new()
	mat_base.albedo_color = Color(0.28, 0.18, 0.10)
	mat_base.roughness = 0.80
	var mat_trim := StandardMaterial3D.new()
	mat_trim.albedo_color = Color(0.95, 0.72, 0.16)
	mat_trim.metallic = 0.72
	mat_trim.roughness = 0.28
	var mat_arrow := StandardMaterial3D.new()
	mat_arrow.albedo_color = Color(1.0, 0.84, 0.22)
	mat_arrow.emission_enabled = true
	mat_arrow.emission = Color(1.0, 0.68, 0.10)
	mat_arrow.emission_energy_multiplier = 1.6

	for pad_name in ["SpeedPad1", "SpeedPad2"]:
		var pad := get_node_or_null(pad_name) as Node3D
		if pad == null:
			continue
		var old_m := pad.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if old_m:
			old_m.visible = false
		_decorate_turbo_pad(pad, 3.2, 4.0, mat_base, mat_trim, mat_arrow)


func _decorate_turbo_pad(parent: Node3D, w: float, d: float, mat_base: StandardMaterial3D, mat_trim: StandardMaterial3D, mat_arrow: StandardMaterial3D) -> void:
	var base := MeshInstance3D.new()
	var bbm := BoxMesh.new()
	bbm.size = Vector3(w, 0.08, d)
	bbm.material = mat_base
	base.mesh = bbm
	parent.add_child(base)

	for sx in [-w * 0.48, w * 0.48]:
		var side_bar := MeshInstance3D.new()
		var sbm := BoxMesh.new()
		sbm.size = Vector3(0.18, 0.12, d)
		sbm.material = mat_trim
		side_bar.mesh = sbm
		side_bar.position = Vector3(sx, 0.02, 0.0)
		parent.add_child(side_bar)

	# 3 pares de chevrónes dorados apuntando hacia adelante (-Z)
	for row in range(3):
		var rz := (float(row) - 1.0) * (d * 0.28)
		for side in [-1.0, 1.0]:
			var bar := MeshInstance3D.new()
			var cbm := BoxMesh.new()
			cbm.size = Vector3(w * 0.36, 0.06, 0.22)
			cbm.material = mat_arrow
			bar.mesh = cbm
			bar.position = Vector3(side * w * 0.14, 0.06, rz)
			bar.rotation.y = side * -0.58
			parent.add_child(bar)


func _upgrade_laser_hazards() -> void:
	# Reemplaza las cajas rojas flotantes por vigas de peligro con postes laterales y extremos dorados
	var mat_post := StandardMaterial3D.new()
	mat_post.albedo_color = Color(0.32, 0.20, 0.12)
	mat_post.roughness = 0.85
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.95, 0.72, 0.18)
	mat_gold.metallic = 0.72
	mat_gold.roughness = 0.28
	var mat_beam := StandardMaterial3D.new()
	mat_beam.albedo_color = Color(0.95, 0.22, 0.16)
	mat_beam.emission_enabled = true
	mat_beam.emission = Color(1.0, 0.18, 0.12)
	mat_beam.emission_energy_multiplier = 1.5

	for h_name in ["LaserHazard1", "LaserHazard2"]:
		var hz := get_node_or_null(h_name) as Node3D
		if hz == null:
			continue
		var old_m := hz.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if old_m:
			old_m.visible = false
		var beam := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 0.18
		bcm.bottom_radius = 0.18
		bcm.height = 4.8
		bcm.radial_segments = 10
		bcm.material = mat_beam
		beam.mesh = bcm
		beam.rotation.z = PI * 0.5
		hz.add_child(beam)

		for sx in [-2.42, 2.42]:
			var post := MeshInstance3D.new()
			var pcm := CylinderMesh.new()
			pcm.top_radius = 0.14
			pcm.bottom_radius = 0.18
			pcm.height = 1.15
			pcm.material = mat_post
			post.mesh = pcm
			post.position = Vector3(sx, -0.15, 0.0)
			hz.add_child(post)

			var cap := MeshInstance3D.new()
			var spm := SphereMesh.new()
			spm.radius = 0.22
			spm.height = 0.44
			spm.material = mat_gold
			cap.mesh = spm
			cap.position = Vector3(sx, 0.45, 0.0)
			hz.add_child(cap)

		# Eje central redondo para que la barra gire como molino sobre la plataforma
		var hub := MeshInstance3D.new()
		var hcm := CylinderMesh.new()
		hcm.top_radius = 0.26
		hcm.bottom_radius = 0.34
		hcm.height = 0.72
		hcm.radial_segments = 12
		hcm.material = mat_post
		hub.mesh = hcm
		hub.position.y = -0.18
		hz.add_child(hub)
		var hub_cap := MeshInstance3D.new()
		var hsp := SphereMesh.new()
		hsp.radius = 0.24
		hsp.height = 0.48
		hsp.material = mat_gold
		hub_cap.mesh = hsp
		hub_cap.position.y = 0.26
		hz.add_child(hub_cap)
		_spin_bars.append(hz)


func _upgrade_finish_arch() -> void:
	# Agrega pilares de piedra y oro + faroles luminosos a FinishArch (antes era una barra flotando)
	var arch := get_node_or_null("FinishArch") as Node3D
	if arch == null:
		return
	var mat_stone := StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.46, 0.36, 0.28)
	mat_stone.roughness = 0.86
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.98, 0.78, 0.20)
	mat_gold.metallic = 0.78
	mat_gold.roughness = 0.24
	var mat_orb := StandardMaterial3D.new()
	mat_orb.albedo_color = Color(1.0, 0.86, 0.36)
	mat_orb.emission_enabled = true
	mat_orb.emission = Color(1.0, 0.76, 0.22)
	mat_orb.emission_energy_multiplier = 2.2

	for sx in [-3.9, 3.9]:
		var pil := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.top_radius = 0.38
		pcm.bottom_radius = 0.52
		pcm.height = 4.6
		pcm.radial_segments = 10
		pcm.material = mat_stone
		pil.mesh = pcm
		pil.position = Vector3(sx, -2.1, 0.0)
		arch.add_child(pil)

		var ring := MeshInstance3D.new()
		var rtm := TorusMesh.new()
		rtm.inner_radius = 0.40
		rtm.outer_radius = 0.56
		rtm.material = mat_gold
		ring.mesh = rtm
		ring.position = Vector3(sx, -0.1, 0.0)
		arch.add_child(ring)

		var orb := MeshInstance3D.new()
		var spm := SphereMesh.new()
		spm.radius = 0.38
		spm.height = 0.76
		spm.material = mat_orb
		orb.mesh = spm
		orb.position = Vector3(sx, 0.65, 0.0)
		arch.add_child(orb)


func _extend_course_and_obstacles() -> void:
	# Mueve la meta hasta z=-128 y agrega un segundo tramo largo lleno de obstáculos nuevos
	var arch := get_node_or_null("FinishArch") as Node3D
	if arch:
		arch.position.z = -128.0
	var fzone := get_node_or_null("FinishZone") as Node3D
	if fzone:
		fzone.position.z = -128.0
	var fall := get_node_or_null("FallHazard") as Area3D
	if fall:
		fall.position.z = -62.0
		var fcol := fall.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if fcol and fcol.shape is BoxShape3D:
			(fcol.shape as BoxShape3D).size = Vector3(140.0, 2.0, 260.0)

	var ext := Node3D.new()
	ext.name = "ExtendedCourse"
	add_child(ext)

	var mat_path := StandardMaterial3D.new()
	mat_path.albedo_color = Color(0.68, 0.52, 0.34)
	mat_path.roughness = 0.86
	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.38, 0.22, 0.12)
	mat_wood.roughness = 0.82
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.95, 0.74, 0.18)
	mat_gold.emission_enabled = true
	mat_gold.emission = Color(0.95, 0.68, 0.12)
	mat_gold.emission_energy_multiplier = 0.85
	var mat_danger := StandardMaterial3D.new()
	mat_danger.albedo_color = Color(0.86, 0.22, 0.14)
	mat_danger.emission_enabled = true
	mat_danger.emission = Color(0.92, 0.24, 0.10)
	mat_danger.emission_energy_multiplier = 0.55

	# Pista amplia de madera/tierra desde z=-70 hasta z=-138 (68m de longitud, 10m de ancho!)
	var track := StaticBody3D.new()
	track.position = Vector3(0.0, -0.5, -104.0)
	var tmi := MeshInstance3D.new()
	var tbm := BoxMesh.new()
	tbm.size = Vector3(10.0, 1.0, 68.0)
	tbm.material = mat_path
	tmi.mesh = tbm
	track.add_child(tmi)
	var tcol := CollisionShape3D.new()
	var tcs := BoxShape3D.new()
	tcs.size = Vector3(10.0, 1.0, 68.0)
	tcol.shape = tcs
	track.add_child(tcol)
	ext.add_child(track)

	# Bases rocosas y piedras de sendero en el tramo extendido (evita aspecto de tabla lisa en el aire)
	var mat_cliff_ext := StandardMaterial3D.new()
	mat_cliff_ext.albedo_color = Color(0.36, 0.26, 0.19)
	mat_cliff_ext.roughness = 0.92
	var mat_stone_ext := StandardMaterial3D.new()
	mat_stone_ext.albedo_color = Color(0.56, 0.48, 0.40)
	mat_stone_ext.roughness = 0.88
	for cz in [-80.0, -96.0, -112.0, -128.0]:
		var ru := MeshInstance3D.new()
		var rum := CylinderMesh.new()
		rum.top_radius = 5.4
		rum.bottom_radius = 2.8
		rum.height = 14.0
		rum.radial_segments = 10
		rum.material = mat_cliff_ext
		ru.mesh = rum
		ru.position = Vector3(0.0, -7.4, cz)
		ext.add_child(ru)
	for st_i in range(16):
		var spz := -74.0 - float(st_i) * 3.8
		var spx := sin(float(st_i) * 1.4) * 1.6
		var st_m := MeshInstance3D.new()
		var stm := CylinderMesh.new()
		stm.top_radius = 0.92
		stm.bottom_radius = 1.02
		stm.height = 0.08
		stm.radial_segments = 7
		stm.material = mat_stone_ext
		st_m.mesh = stm
		st_m.position = Vector3(spx, 0.03, spz)
		ext.add_child(st_m)

	# Vallas laterales y farolas otoñales montadas SOBRE la valla (cero farolas flotando)
	var mat_lamp := StandardMaterial3D.new()
	mat_lamp.albedo_color = Color(1.0, 0.82, 0.34)
	mat_lamp.emission_enabled = true
	mat_lamp.emission = Color(1.0, 0.74, 0.22)
	mat_lamp.emission_energy_multiplier = 1.8
	var mat_trunk := StandardMaterial3D.new()
	mat_trunk.albedo_color = Color(0.32, 0.20, 0.12)
	var leaf_cols := [Color(0.88, 0.42, 0.12), Color(0.76, 0.18, 0.14), Color(0.92, 0.68, 0.14)]

	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(0.32, 0.28, 68.0)
		rbm.material = mat_wood
		rail.mesh = rbm
		rail.position = Vector3(side * 4.88, 0.68, -104.0)
		ext.add_child(rail)

		for idx in range(7):
			var z := -76.0 - float(idx) * 9.0
			var base_p := MeshInstance3D.new()
			var bpm := BoxMesh.new()
			bpm.size = Vector3(0.46, 0.82, 0.46)
			bpm.material = mat_cliff_ext
			base_p.mesh = bpm
			base_p.position = Vector3(side * 4.88, 0.36, z)
			ext.add_child(base_p)
			var post := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.11
			pm.bottom_radius = 0.15
			pm.height = 1.5
			pm.material = mat_wood
			post.mesh = pm
			post.position = Vector3(side * 4.88, 1.35, z)
			ext.add_child(post)
			var orb := MeshInstance3D.new()
			var om := SphereMesh.new()
			om.radius = 0.22
			om.height = 0.44
			om.material = mat_lamp
			orb.mesh = om
			orb.position = Vector3(side * 4.88, 2.22, z)
			ext.add_child(orb)

			# Árboles otoñales flanqueando el tramo largo (anclados con tronco hasta el valle)
			var tr := MeshInstance3D.new()
			var trm := CylinderMesh.new()
			trm.top_radius = 0.25
			trm.bottom_radius = 0.52
			trm.height = 17.5
			trm.material = mat_trunk
			tr.mesh = trm
			tr.position = Vector3(side * 7.8, -5.6, z)
			ext.add_child(tr)
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = leaf_cols[(idx + (0 if side < 0 else 1)) % 3]
			for blob in [Vector3(0, 3.6, 0), Vector3(0.85, 3.0, 0.45), Vector3(-0.8, 3.1, -0.4)]:
				var cr := MeshInstance3D.new()
				var crm := SphereMesh.new()
				crm.radius = 1.65 if blob.y > 3.4 else 1.12
				crm.height = crm.radius * 1.58
				crm.radial_segments = 8
				crm.rings = 5
				crm.material = cmat
				cr.mesh = crm
				cr.position = Vector3(side * 7.8, 0.0, z) + blob
				ext.add_child(cr)

	# Checkpoint 2 intermedio en z = -96
	var cp2 := Area3D.new()
	cp2.position = Vector3(0.0, 1.2, -96.0)
	var cp_col := CollisionShape3D.new()
	var cp_bs := BoxShape3D.new()
	cp_bs.size = Vector3(9.0, 3.0, 3.5)
	cp_col.shape = cp_bs
	cp2.add_child(cp_col)
	var cp_pad := MeshInstance3D.new()
	var cp_pm := CylinderMesh.new()
	cp_pm.top_radius = 2.6
	cp_pm.bottom_radius = 2.7
	cp_pm.height = 0.14
	cp_pm.radial_segments = 16
	cp_pm.material = mat_gold
	cp_pad.mesh = cp_pm
	cp_pad.position.y = -1.12
	cp2.add_child(cp_pad)
	var cp_lbl := Label3D.new()
	cp_lbl.text = "★ CHECKPOINT 2 ★"
	cp_lbl.position = Vector3(0.0, 1.3, 0.0)
	cp_lbl.font_size = 52
	cp_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cp_lbl.modulate = Color(1.0, 0.94, 0.72)
	cp_lbl.outline_size = 12
	cp2.add_child(cp_lbl)
	cp2.body_entered.connect(func(body: Node3D) -> void:
		if body == player and not _race_finished:
			_current_checkpoint = Vector3(0.0, 1.2, -96.0)
			_play_sfx("collect")
			hud.set_objective("★ ¡Checkpoint 2 guardado!")
	)
	ext.add_child(cp2)

	# 2 Barras / molinos giratorios horizontales con eje central sólido de piedra y oro
	for bz in [-83.0, -111.0]:
		var hub := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.48
		hm.bottom_radius = 0.62
		hm.height = 1.35
		hm.radial_segments = 10
		hm.material = mat_cliff_ext
		hub.mesh = hm
		hub.position = Vector3(0.0, 0.65, bz)
		ext.add_child(hub)
		var hub_cap := MeshInstance3D.new()
		var hcm := CylinderMesh.new()
		hcm.top_radius = 0.36
		hcm.bottom_radius = 0.50
		hcm.height = 0.25
		hcm.material = mat_gold
		hub_cap.mesh = hcm
		hub_cap.position = Vector3(0.0, 1.35, bz)
		ext.add_child(hub_cap)

		var pivot := Node3D.new()
		pivot.position = Vector3(0.0, 0.75, bz)
		var bar := Area3D.new()
		var bmi := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 0.28
		bcm.bottom_radius = 0.28
		bcm.height = 8.4
		bcm.material = mat_danger
		bmi.mesh = bcm
		bmi.rotation.z = PI * 0.5
		bar.add_child(bmi)
		for sx in [-4.15, 4.15]:
			var bcap := MeshInstance3D.new()
			var bcm_cap := SphereMesh.new()
			bcm_cap.radius = 0.36
			bcm_cap.height = 0.72
			bcm_cap.material = mat_gold
			bcap.mesh = bcm_cap
			bcap.position.x = sx
			bar.add_child(bcap)
		var bcol := CollisionShape3D.new()
		var bcs := BoxShape3D.new()
		bcs.size = Vector3(8.4, 0.55, 0.55)
		bcol.shape = bcs
		bar.add_child(bcol)
		bar.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_play_sfx("alert")
				player.global_position = _current_checkpoint
				player.velocity = Vector3.ZERO
		)
		pivot.add_child(bar)
		ext.add_child(pivot)
		_spin_bars.append(pivot)

	# 2 Troncos deslizantes laterales que cruzan el camino
	for i in 2:
		var sz: float = -90.0 if i == 0 else -118.0
		var slog := Area3D.new()
		slog.position = Vector3(0.0, 0.7, sz)
		var smi := MeshInstance3D.new()
		var scm := CylinderMesh.new()
		scm.top_radius = 0.58
		scm.bottom_radius = 0.58
		scm.height = 3.2
		scm.material = mat_wood
		smi.mesh = scm
		smi.rotation.z = PI * 0.5
		slog.add_child(smi)
		var scol := CollisionShape3D.new()
		var scs := BoxShape3D.new()
		scs.size = Vector3(3.2, 1.0, 1.0)
		scol.shape = scs
		slog.add_child(scol)
		slog.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_play_sfx("alert")
				player.global_position = _current_checkpoint
				player.velocity = Vector3.ZERO
		)
		ext.add_child(slog)
		_sliding_logs.append({"node": slog, "phase": float(i) * PI, "speed": 1.6 + float(i) * 0.35})

	# 2 Zonas de turbo otoñal (velocidad extra!) con flechas luminosas
	var mat_tbase := StandardMaterial3D.new()
	mat_tbase.albedo_color = Color(0.28, 0.18, 0.10)
	mat_tbase.roughness = 0.80
	for tz in [-76.0, -104.0]:
		var turbo := Area3D.new()
		turbo.position = Vector3(0.0, 0.08, tz)
		_decorate_turbo_pad(turbo, 3.6, 4.5, mat_tbase, mat_gold, mat_gold)
		var t_col := CollisionShape3D.new()
		var t_cs := BoxShape3D.new()
		t_cs.size = Vector3(3.6, 1.2, 4.5)
		t_col.shape = t_cs
		turbo.add_child(t_col)
		turbo.body_entered.connect(func(body: Node3D) -> void:
			if body == player:
				player.apply_speed_boost(1.55, 2.2)
				_play_sfx("jump")
				hud.set_objective("💨 ¡Turbo otoñal activado!")
		)
		ext.add_child(turbo)


func _build_river_and_maple_mountain() -> void:
	# Reubica la Meta Final a z = -352 (Valle de los Puentes de Arce extendido) y amplía la red de caída
	var arch := get_node_or_null("FinishArch") as Node3D
	if arch:
		arch.position = Vector3(0.0, 4.2, -352.0)
	var fzone := get_node_or_null("FinishZone") as Node3D
	if fzone:
		fzone.position = Vector3(0.0, 2.2, -352.0)
	var fall := get_node_or_null("FallHazard") as Area3D
	if fall:
		fall.position = Vector3(0.0, -9.0, -175.0)
		var fcol := fall.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if fcol and fcol.shape is BoxShape3D:
			(fcol.shape as BoxShape3D).size = Vector3(200.0, 2.0, 480.0)

	var mtn := Node3D.new()
	mtn.name = "MapleMountainExpedition"
	add_child(mtn)

	var mat_rock := StandardMaterial3D.new()
	mat_rock.albedo_color = Color(0.42, 0.30, 0.22)
	mat_rock.roughness = 0.90
	var mat_grass_gold := StandardMaterial3D.new()
	mat_grass_gold.albedo_color = Color(0.76, 0.48, 0.16)
	mat_grass_gold.roughness = 0.86
	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.38, 0.22, 0.12)
	mat_wood.roughness = 0.82
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.98, 0.78, 0.18)
	mat_gold.metallic = 0.80
	mat_gold.roughness = 0.24
	mat_gold.emission_enabled = true
	mat_gold.emission = Color(0.96, 0.68, 0.12)
	mat_gold.emission_energy_multiplier = 0.75
	var mat_cap := StandardMaterial3D.new()
	mat_cap.albedo_color = Color(0.92, 0.26, 0.18)
	mat_cap.roughness = 0.45
	var mat_stem := StandardMaterial3D.new()
	mat_stem.albedo_color = Color(0.96, 0.90, 0.78)
	mat_stem.roughness = 0.78

	# --- 1. CRUCE DEL RÍO OTOÑAL (z = -138 a -158) ---
	var river := MeshInstance3D.new()
	var r_pm := PlaneMesh.new()
	r_pm.size = Vector2(96.0, 26.0)
	var wshader := load("res://assets/shaders/river_autumn.gdshader") as Shader
	if wshader:
		var wsm := ShaderMaterial.new()
		wsm.shader = wshader
		r_pm.material = wsm
	river.mesh = r_pm
	river.position = Vector3(0.0, -1.35, -148.0)
	mtn.add_child(river)

	# Orillas de piedra y roca orgánica en ambos márgenes del río (oculta bordes rectos)
	for bank_z in [-136.8, -159.2]:
		for bx_i in range(13):
			var bx := -36.0 + float(bx_i) * 6.0
			var rock := MeshInstance3D.new()
			var rkm := SphereMesh.new()
			rkm.radius = 2.6 + float(bx_i % 3) * 0.75
			rkm.height = 2.2
			rkm.radial_segments = 9
			rkm.rings = 5
			rkm.material = mat_rock
			rock.mesh = rkm
			rock.position = Vector3(bx, -1.1, bank_z + sin(float(bx_i) * 1.4) * 0.8)
			mtn.add_child(rock)

	# Cruce del río: SOLO troncos flotantes móviles centrados (sin puente fácil)
	var mat_cut_wood := StandardMaterial3D.new()
	mat_cut_wood.albedo_color = Color(0.84, 0.68, 0.44)
	mat_cut_wood.roughness = 0.82
	var mat_foam := StandardMaterial3D.new()
	mat_foam.albedo_color = Color(0.92, 0.98, 1.0, 0.72)
	mat_foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_foam.roughness = 0.4

	for i in 3:
		var lz := -141.5 - float(i) * 6.5
		var lbody := AnimatableBody3D.new()
		lbody.position = Vector3(0.0, -0.58, lz)
		var lmi := MeshInstance3D.new()
		var lcm := CylinderMesh.new()
		lcm.top_radius = 0.78
		lcm.bottom_radius = 0.78
		lcm.height = 5.2
		lcm.radial_segments = 12
		lcm.material = mat_wood
		lmi.mesh = lcm
		lmi.rotation.z = PI * 0.5
		lbody.add_child(lmi)

		# Aros metálicos dorados y tapas de madera cortada en ambos extremos
		for sx in [-1.95, 1.95]:
			var band := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.81
			bcm.bottom_radius = 0.81
			bcm.height = 0.24
			bcm.radial_segments = 12
			bcm.material = mat_gold
			band.mesh = bcm
			band.rotation.z = PI * 0.5
			band.position.x = sx
			lbody.add_child(band)
		for sx in [-2.61, 2.61]:
			var cap_w := MeshInstance3D.new()
			var cw_m := CylinderMesh.new()
			cw_m.top_radius = 0.72
			cw_m.bottom_radius = 0.72
			cw_m.height = 0.06
			cw_m.radial_segments = 12
			cw_m.material = mat_cut_wood
			cap_w.mesh = cw_m
			cap_w.rotation.z = PI * 0.5
			cap_w.position.x = sx
			lbody.add_child(cap_w)

		# Halo plano de onda/espuma alrededor del tronco en el agua
		var wake := MeshInstance3D.new()
		var wm := TorusMesh.new()
		wm.inner_radius = 2.0
		wm.outer_radius = 2.45
		wm.rings = 20
		wm.ring_segments = 6
		wm.material = mat_foam
		wake.mesh = wm
		wake.position.y = -0.68
		wake.scale = Vector3(1.38, 0.25, 0.65)
		lbody.add_child(wake)

		var lcol := CollisionShape3D.new()
		var lcs := BoxShape3D.new()
		lcs.size = Vector3(5.2, 0.85, 1.65)
		lcol.shape = lcs
		lbody.add_child(lcol)
		mtn.add_child(lbody)
		_river_logs.append({"node": lbody, "base_x": 0.0, "phase": float(i) * 1.9})

	# --- 2. GRAN MONTAÑA DE ARCE ESCALABLE EN ESPIRAL (y = 0 → 13.6) ---
	var mtn_body := StaticBody3D.new()
	mtn_body.name = "MapleMountainSolid"
	mtn_body.position = Vector3(0.0, 6.2, -177.0)
	var mtn_core := MeshInstance3D.new()
	var mcm := CylinderMesh.new()
	mcm.top_radius = 4.6
	mcm.bottom_radius = 10.4
	mcm.height = 14.2
	mcm.radial_segments = 14
	mcm.material = mat_rock
	mtn_core.mesh = mcm
	mtn_body.add_child(mtn_core)
	var mtn_col := CollisionShape3D.new()
	mtn_col.shape = mcm.create_trimesh_shape()
	mtn_body.add_child(mtn_col)
	mtn.add_child(mtn_body)

	# Anillos de piedra/musgo otoñal para darle estratos bonitos a la montaña
	for ry in [2.0, 6.2, 10.4]:
		var band := MeshInstance3D.new()
		var bm := TorusMesh.new()
		var br := lerpf(9.6, 5.8, (ry - 2.0) / 8.4)
		bm.inner_radius = br - 0.35
		bm.outer_radius = br + 0.35
		bm.rings = 20
		bm.ring_segments = 6
		bm.material = mat_grass_gold
		band.mesh = bm
		band.position = Vector3(0.0, ry, -177.0)
		mtn.add_child(band)

	# Helper local para crear setas trampolín grandes y muy visibles (sin enterrarse)
	var spawn_bouncer := func(bpos: Vector3, jump_v: float) -> void:
		var mush := Area3D.new()
		mush.position = bpos
		var stem := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.36
		sm.bottom_radius = 0.48
		sm.height = 0.72
		sm.material = mat_stem
		stem.mesh = sm
		stem.position.y = 0.36
		mush.add_child(stem)
		var cap := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 1.02
		cm.height = 0.74
		cm.material = mat_cap
		cap.mesh = cm
		cap.position.y = 0.78
		mush.add_child(cap)
		for spot_p in [Vector3(0.0, 1.13, 0.0), Vector3(0.55, 0.96, 0.35), Vector3(-0.52, 0.96, 0.32), Vector3(0.32, 0.96, -0.52), Vector3(-0.42, 0.95, -0.45)]:
			var sp := MeshInstance3D.new()
			var spm := SphereMesh.new()
			spm.radius = 0.14
			spm.height = 0.10
			spm.material = mat_stem
			sp.mesh = spm
			sp.position = spot_p
			mush.add_child(sp)
		var ring_m := MeshInstance3D.new()
		var rtm := TorusMesh.new()
		rtm.inner_radius = 1.05
		rtm.outer_radius = 1.18
		rtm.material = mat_gold
		ring_m.mesh = rtm
		ring_m.position.y = 0.14
		mush.add_child(ring_m)
		var mcol := CollisionShape3D.new()
		var mcs := CylinderShape3D.new()
		mcs.radius = 1.25
		mcs.height = 1.1
		mcol.shape = mcs
		mcol.position.y = 0.75
		mush.add_child(mcol)
		mush.body_entered.connect(func(body: Node3D) -> void:
			if body == player:
				player.velocity.y = jump_v
				_play_sfx("jump")
				var tw := create_tween()
				tw.tween_property(cap, "scale", Vector3(1.25, 0.68, 1.25), 0.08)
				tw.tween_property(cap, "scale", Vector3.ONE, 0.18)
		)
		mtn.add_child(mush)

	# 6 terrazas amplias bien separadas de la ladera (ninguna seta queda enterrada ni detrás de la barrera)
	var terraces := [
		Vector3(0.0, 0.0, -162.5),
		Vector3(9.8, 2.6, -166.5),
		Vector3(12.2, 5.4, -174.5),
		Vector3(9.6, 8.2, -180.5),
		Vector3(0.0, 11.0, -165.8), # Justo delante de la Bandera (sin chocar con la barrera de z = -184!)
		Vector3(0.0, 13.6, -177.0), # CIMA!
	]
	for i in terraces.size():
		var tpos: Vector3 = terraces[i]
		var is_summit := (i == terraces.size() - 1)
		var rad := 7.6 if is_summit else 4.8
		var t_body := StaticBody3D.new()
		t_body.position = tpos
		var tmi := MeshInstance3D.new()
		var tcm := CylinderMesh.new()
		tcm.top_radius = rad
		tcm.bottom_radius = rad * 0.72
		tcm.height = 1.2
		tcm.radial_segments = 16
		tcm.material = mat_grass_gold
		tmi.mesh = tcm
		t_body.add_child(tmi)
		var rim_t := MeshInstance3D.new()
		var rtm := TorusMesh.new()
		rtm.inner_radius = rad - 0.18
		rtm.outer_radius = rad + 0.08
		rtm.rings = 24
		rtm.ring_segments = 6
		rtm.material = mat_gold
		rim_t.mesh = rtm
		rim_t.position.y = 0.56
		t_body.add_child(rim_t)
		var tcol := CollisionShape3D.new()
		var tcs := CylinderShape3D.new()
		tcs.radius = rad
		tcs.height = 1.2
		tcol.shape = tcs
		t_body.add_child(tcol)
		mtn.add_child(t_body)

		# 1 solo trampolín gigante centrado por terraza (apunta limpio hacia el siguiente nivel / bandera)
		if not is_summit:
			spawn_bouncer.call(tpos + Vector3(0.0, 0.58, 0.0), 9.2)

	# 2 setas extra al inicio del lado izquierdo como ruta alternativa directa
	spawn_bouncer.call(Vector3(-5.8, 0.58, -162.5), 9.6)
	spawn_bouncer.call(Vector3(-10.2, 4.2, -172.0), 9.8)

	# Árboles otoñales decorando la cima del mirador
	var mat_leaf_top := StandardMaterial3D.new()
	mat_leaf_top.albedo_color = Color(0.92, 0.32, 0.12)
	for tx in [-5.2, 5.2]:
		var tr_m := MeshInstance3D.new()
		var trm_c := CylinderMesh.new()
		trm_c.top_radius = 0.2
		trm_c.bottom_radius = 0.3
		trm_c.height = 2.6
		trm_c.material = mat_wood
		tr_m.mesh = trm_c
		tr_m.position = Vector3(tx, 15.3, -174.5)
		mtn.add_child(tr_m)
		var cr_m := MeshInstance3D.new()
		var crm_c := SphereMesh.new()
		crm_c.radius = 1.45
		crm_c.height = 2.2
		crm_c.material = mat_leaf_top
		cr_m.mesh = crm_c
		cr_m.position = Vector3(tx, 17.0, -174.5)
		mtn.add_child(cr_m)

	# --- 3. CIMA: CHECKPOINT 3 + BANDERA DORADA VISIBLE (BONUS ×2) ---
	var flag_pedestal := Node3D.new()
	flag_pedestal.name = "SummitGoldenFlag"
	flag_pedestal.position = Vector3(0.0, 14.2, -177.0)
	var fp_pole := MeshInstance3D.new()
	var fp_pm := CylinderMesh.new()
	fp_pm.top_radius = 0.09
	fp_pm.bottom_radius = 0.12
	fp_pm.height = 3.6
	fp_pm.material = mat_gold
	fp_pole.mesh = fp_pm
	fp_pole.position.y = 1.8
	flag_pedestal.add_child(fp_pole)
	var fp_cloth := MeshInstance3D.new()
	var fp_cm := BoxMesh.new()
	fp_cm.size = Vector3(1.6, 0.95, 0.10)
	var fp_cmat := StandardMaterial3D.new()
	fp_cmat.albedo_color = Color(1.0, 0.72, 0.14)
	fp_cmat.emission_enabled = true
	fp_cmat.emission = Color(1.0, 0.62, 0.10)
	fp_cmat.emission_energy_multiplier = 1.6
	fp_cm.material = fp_cmat
	fp_cloth.mesh = fp_cm
	fp_cloth.position = Vector3(0.85, 2.95, 0.0)
	flag_pedestal.add_child(fp_cloth)
	var fp_ring := MeshInstance3D.new()
	var fp_tm := TorusMesh.new()
	fp_tm.inner_radius = 2.0
	fp_tm.outer_radius = 2.3
	fp_tm.material = mat_gold
	fp_ring.mesh = fp_tm
	fp_ring.position.y = 0.15
	flag_pedestal.add_child(fp_ring)

	# Haz vertical dorado guía para identificar la Bandera desde lejos
	var beacon := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.55
	bcm.bottom_radius = 0.95
	bcm.height = 18.0
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(1.0, 0.84, 0.24, 0.20)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.emission_enabled = true
	bmat.emission = Color(1.0, 0.76, 0.18)
	bmat.emission_energy_multiplier = 1.4
	bcm.material = bmat
	beacon.mesh = bcm
	beacon.position.y = 9.0
	flag_pedestal.add_child(beacon)
	mtn.add_child(flag_pedestal)

	var cp3 := Area3D.new()
	cp3.position = Vector3(0.0, 15.0, -177.0)
	var cp3_col := CollisionShape3D.new()
	var cp3_cs := CylinderShape3D.new()
	cp3_cs.radius = 2.6 # Solo al llegar al centro!
	cp3_cs.height = 4.0
	cp3_col.shape = cp3_cs
	cp3.add_child(cp3_col)
	cp3.body_entered.connect(func(body: Node3D) -> void:
		if body == player and not _race_finished:
			_collect_summit_flag()
	)
	mtn.add_child(cp3)

	# Barrera mágica dorada amplia y alta que bloquea la bajada hasta agarrar la Bandera
	var barrier := StaticBody3D.new()
	barrier.name = "RampFlagBarrier"
	barrier.position = Vector3(0.0, 16.5, -184.0)
	var bar_mi := MeshInstance3D.new()
	var bar_bm := BoxMesh.new()
	bar_bm.size = Vector3(9.6, 7.5, 0.35)
	var bar_mat := StandardMaterial3D.new()
	bar_mat.albedo_color = Color(1.0, 0.78, 0.20, 0.42)
	bar_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bar_mat.emission_enabled = true
	bar_mat.emission = Color(1.0, 0.72, 0.14)
	bar_mat.emission_energy_multiplier = 1.4
	bar_bm.material = bar_mat
	bar_mi.mesh = bar_bm
	barrier.add_child(bar_mi)
	var bar_col := CollisionShape3D.new()
	var bar_cs := BoxShape3D.new()
	bar_cs.size = Vector3(9.6, 7.5, 0.6)
	bar_col.shape = bar_cs
	barrier.add_child(bar_col)
	var bar_lbl := Label3D.new()
	bar_lbl.text = "🔒 Toma la Bandera en el centro"
	bar_lbl.position = Vector3(0.0, 1.8, 0.0)
	bar_lbl.font_size = 46
	bar_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bar_lbl.modulate = Color(1.0, 0.94, 0.70)
	barrier.add_child(bar_lbl)
	for sx in [-4.8, 4.8]:
		var bpil := MeshInstance3D.new()
		var bpm := CylinderMesh.new()
		bpm.top_radius = 0.36
		bpm.bottom_radius = 0.48
		bpm.height = 7.8
		bpm.material = mat_rock
		bpil.mesh = bpm
		bpil.position.x = sx
		barrier.add_child(bpil)
		var btop := MeshInstance3D.new()
		var btm := SphereMesh.new()
		btm.radius = 0.46
		btm.height = 0.92
		btm.material = mat_gold
		btop.mesh = btm
		btop.position = Vector3(sx, 4.1, 0.0)
		barrier.add_child(btop)
	mtn.add_child(barrier)
	_ramp_barrier = barrier

	var summit_lbl := Label3D.new()
	summit_lbl.text = "🚩 CIMA DEL ARCE\n(Checkpoint 3 · ×2 Monedas)"
	summit_lbl.position = Vector3(0.0, 18.2, -177.0)
	summit_lbl.font_size = 64
	summit_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	summit_lbl.modulate = Color(1.0, 0.94, 0.70)
	summit_lbl.outline_size = 14
	mtn.add_child(summit_lbl)

	# --- 4. GRAN BAJADA VELOZ (z = -184, y = 13.6 → z = -236, y = 0.0) ---
	var ramp := StaticBody3D.new()
	ramp.position = Vector3(0.0, 6.4, -210.0)
	ramp.rotation.x = -atan2(13.6, 52.0) # Negativo: baja desde la cima (-184) hasta la Meta (-236)!
	var rmi := MeshInstance3D.new()
	var rbm := BoxMesh.new()
	rbm.size = Vector3(8.5, 0.8, 56.0)
	rbm.material = mat_grass_gold
	rmi.mesh = rbm
	ramp.add_child(rmi)
	var rcol := CollisionShape3D.new()
	var rcs := BoxShape3D.new()
	rcs.size = Vector3(8.5, 0.8, 56.0)
	rcol.shape = rcs
	ramp.add_child(rcol)
	for side in [-4.2, 4.2]:
		var rr := MeshInstance3D.new()
		var rrm := BoxMesh.new()
		rrm.size = Vector3(0.32, 0.65, 56.0)
		rrm.material = mat_wood
		rr.mesh = rrm
		rr.position = Vector3(side, 0.7, 0.0)
		ramp.add_child(rr)
	mtn.add_child(ramp)

	# 3 Arcos de turbo dorado + fila de monedas a lo largo de toda la bajada
	for i in 3:
		var tz := -196.0 - float(i) * 14.0
		var ty := lerpf(10.4, 3.2, float(i) / 2.0)
		var ring_turbo := Area3D.new()
		ring_turbo.position = Vector3(0.0, ty + 1.5, tz)
		var ring_mi := MeshInstance3D.new()
		var ring_tm := TorusMesh.new()
		ring_tm.inner_radius = 2.4
		ring_tm.outer_radius = 2.8
		ring_tm.material = mat_gold
		ring_mi.mesh = ring_tm
		ring_turbo.add_child(ring_mi)
		var rt_col := CollisionShape3D.new()
		var rt_sp := SphereShape3D.new()
		rt_sp.radius = 2.9
		rt_col.shape = rt_sp
		ring_turbo.add_child(rt_col)
		ring_turbo.body_entered.connect(func(body: Node3D) -> void:
			if body == player:
				player.apply_speed_boost(1.75, 2.8)
				_play_sfx("jump")
				hud.set_objective("🔥 ¡Super Turbo de Bajada!")
		)
		mtn.add_child(ring_turbo)

	# 8 monedas doradas guiando toda la bajada veloz
	for ci in range(8):
		var cz := -188.0 - float(ci) * 6.0
		var cy := lerpf(12.8, 1.5, float(ci) / 7.0)
		var c_area := Area3D.new()
		c_area.position = Vector3(sin(float(ci) * 1.1) * 1.6, cy + 0.9, cz)
		var c_mi := MeshInstance3D.new()
		var c_cm := CylinderMesh.new()
		c_cm.top_radius = 0.45
		c_cm.bottom_radius = 0.45
		c_cm.height = 0.14
		c_cm.material = mat_gold
		c_mi.mesh = c_cm
		c_mi.rotation.x = PI * 0.5
		c_area.add_child(c_mi)
		var c_col := CollisionShape3D.new()
		var c_sp := SphereShape3D.new()
		c_sp.radius = 0.9
		c_col.shape = c_sp
		c_area.add_child(c_col)
		c_area.body_entered.connect(func(body: Node3D) -> void:
			if body == player and c_area.visible:
				_on_coin_picked(c_area)
		)
		mtn.add_child(c_area)
		_spinning_coins.append(c_mi)

	# Plataforma extendida del Desafío Final hasta la Meta en z = -282
	var finish_pad := StaticBody3D.new()
	finish_pad.position = Vector3(0.0, -0.5, -261.0)
	var fpmi := MeshInstance3D.new()
	var fpbm := BoxMesh.new()
	fpbm.size = Vector3(13.0, 1.0, 56.0)
	fpbm.material = mat_grass_gold
	fpmi.mesh = fpbm
	finish_pad.add_child(fpmi)
	var fpcol := CollisionShape3D.new()
	var fpcs := BoxShape3D.new()
	fpcs.size = Vector3(13.0, 1.0, 56.0)
	fpcol.shape = fpcs
	finish_pad.add_child(fpcol)
	mtn.add_child(finish_pad)

	# Barandas laterales y faroles a lo largo de la recta final (z = -234 → -288)
	for side in [-6.35, 6.35]:
		var f_rail := MeshInstance3D.new()
		var frm := BoxMesh.new()
		frm.size = Vector3(0.32, 0.72, 56.0)
		frm.material = mat_wood
		f_rail.mesh = frm
		f_rail.position = Vector3(side, 0.36, -261.0)
		mtn.add_child(f_rail)


func _attach_golden_flag_to_player() -> void:
	if is_instance_valid(_flag_node) or not is_instance_valid(player):
		return
	var flag := Node3D.new()
	flag.position = Vector3(0.0, 2.1, -0.25)
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.04
	pm.bottom_radius = 0.04
	pm.height = 1.4
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.95, 0.78, 0.22)
	pm.material = pmat
	pole.mesh = pm
	flag.add_child(pole)
	var cloth := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(0.75, 0.45, 0.06)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(1.0, 0.62, 0.12)
	cmat.emission_enabled = true
	cmat.emission = Color(1.0, 0.56, 0.10)
	cmat.emission_energy_multiplier = 0.9
	cm.material = cmat
	cloth.mesh = cm
	cloth.position = Vector3(0.4, 0.45, 0.0)
	flag.add_child(cloth)
	player.add_child(flag)
	_flag_node = flag


func _ensure_flag_warning_ui() -> void:
	if is_instance_valid(_flag_warn_layer):
		return
	var layer := CanvasLayer.new()
	layer.layer = 18
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_TOP_WIDE)
	cc.offset_top = 110.0
	cc.offset_bottom = 240.0
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 0)
	var cst := StyleBoxFlat.new()
	cst.bg_color = Color(0.26, 0.06, 0.08, 0.90)
	cst.set_border_width_all(3)
	cst.border_color = Color(1.0, 0.78, 0.20, 0.96)
	cst.set_corner_radius_all(16)
	cst.content_margin_left = 22
	cst.content_margin_right = 22
	cst.content_margin_top = 12
	cst.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", cst)
	cc.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	card.add_child(vb)

	var title := Label.new()
	title.text = "⚠  ¡FALTA LA BANDERA!  ⚠"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42))
	vb.add_child(title)

	var sub := Label.new()
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(1.0, 0.96, 0.92))
	vb.add_child(sub)
	_flag_warn_sub = sub

	layer.visible = false
	add_child(layer)
	_flag_warn_layer = layer


func _flash_gold_return() -> void:
	var fl := CanvasLayer.new()
	fl.layer = 19
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = Color(1.0, 0.84, 0.28, 0.55)
	fl.add_child(r)
	add_child(fl)
	var tw := create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.45)
	tw.tween_callback(fl.queue_free)


func _collect_summit_flag() -> void:
	_current_checkpoint = Vector3(0.0, 15.2, -177.0)
	_flag_warn_active = false
	_flag_warn_timer = 0.0
	if is_instance_valid(_flag_warn_layer):
		_flag_warn_layer.visible = false
	var sflag := find_child("SummitGoldenFlag", true, false) as Node3D
	if sflag:
		sflag.visible = false
	if is_instance_valid(_ramp_barrier):
		_ramp_barrier.visible = false
		_ramp_barrier.process_mode = Node.PROCESS_MODE_DISABLED
	if not _has_golden_flag:
		_has_golden_flag = true
		if _summit_claimed_by.is_empty():
			_summit_claimed_by = GameState.player_name
			MissionManager.session_score += 100
			hud.set_score(MissionManager.session_score)
			if _is_multiplayer:
				var nm := get_node_or_null("/root/NakamaManager")
				if nm and nm.has_method("send_expedition_event"):
					nm.send_expedition_event("race_summit", GameState.player_name)
		_attach_golden_flag_to_player()
		_trigger_night_escape()


func _trigger_night_escape() -> void:
	if _escape_active:
		return
	_escape_active = true
	_escape_grace_timer = 2.0 # 2 segundos de ventaja antes de que arranquen los lobos
	_time_left = minf(_time_left, 68.0)
	_play_sfx("alert")
	hud.set_objective("⚠ ¡ESCAPE NOCTURNO! ¡Corre a la Meta! (68s)")

	# 1. Oscurecer de verdad el mundo (sol + ambiente + niebla nocturna)
	if is_instance_valid(sun_light):
		var tw := create_tween().set_parallel(true)
		tw.tween_property(sun_light, "light_energy", 0.22, 0.9)
		tw.tween_property(sun_light, "light_color", Color(0.45, 0.36, 0.78), 0.9)
	var we := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we and we.environment:
		var env := we.environment.duplicate() as Environment
		we.environment = env
		env.ambient_light_energy = 0.08
		env.ambient_light_color = Color(0.20, 0.16, 0.38)
		env.fog_light_color = Color(0.08, 0.07, 0.20)
		env.fog_density = 0.014
		env.adjustment_brightness = 0.72

	# 2. Linterna/aura cálida sobre el jugador para ver bien la bajada en la oscuridad
	if is_instance_valid(player) and not is_instance_valid(_player_lantern):
		var l := OmniLight3D.new()
		l.position = Vector3(0.0, 2.2, 0.0)
		l.light_color = Color(1.0, 0.82, 0.44)
		l.light_energy = 2.8
		l.omni_range = 16.0
		player.add_child(l)
		_player_lantern = l

	# 3. 3 animalitos perseguidores rápidos (ojos rojos brillantes + orejas + cola)
	var mat_body := StandardMaterial3D.new()
	mat_body.albedo_color = Color(0.14, 0.12, 0.20)
	mat_body.roughness = 0.72
	var mat_eye := StandardMaterial3D.new()
	mat_eye.albedo_color = Color(1.0, 0.18, 0.18)
	mat_eye.emission_enabled = true
	mat_eye.emission = Color(1.0, 0.12, 0.12)
	mat_eye.emission_energy_multiplier = 2.6

	var spawn_offsets := [
		Vector3(-2.6, 14.4, -172.0),
		Vector3(2.6, 14.4, -172.0),
		Vector3(0.0, 14.4, -170.5),
	]
	for idx in spawn_offsets.size():
		var ch := Node3D.new()
		ch.position = spawn_offsets[idx]
		var body_m := MeshInstance3D.new()
		var bm := SphereMesh.new()
		bm.radius = 0.58
		bm.height = 1.05
		bm.material = mat_body
		body_m.mesh = bm
		body_m.position.y = 0.52
		ch.add_child(body_m)
		for sx in [-0.28, 0.28]:
			var ear := MeshInstance3D.new()
			var em := CylinderMesh.new()
			em.top_radius = 0.0
			em.bottom_radius = 0.16
			em.height = 0.42
			em.material = mat_body
			ear.mesh = em
			ear.position = Vector3(sx, 1.08, 0.0)
			ch.add_child(ear)
			var eye := MeshInstance3D.new()
			var eym := SphereMesh.new()
			eym.radius = 0.10
			eym.height = 0.20
			eym.material = mat_eye
			eye.mesh = eym
			eye.position = Vector3(sx * 0.75, 0.68, -0.48)
			ch.add_child(eye)
		var snout := MeshInstance3D.new()
		var snm := CylinderMesh.new()
		snm.top_radius = 0.10
		snm.bottom_radius = 0.24
		snm.height = 0.46
		snm.material = mat_body
		snout.mesh = snm
		snout.rotation.x = -PI * 0.5
		snout.position = Vector3(0.0, 0.52, -0.62)
		ch.add_child(snout)
		var tail := MeshInstance3D.new()
		var tlm := CylinderMesh.new()
		tlm.top_radius = 0.06
		tlm.bottom_radius = 0.22
		tlm.height = 0.75
		tlm.material = mat_body
		tail.mesh = tlm
		tail.rotation.x = 0.75
		tail.position = Vector3(0.0, 0.58, 0.68)
		ch.add_child(tail)
		add_child(ch)
		_chasers.append(ch)

	# 4. Obstáculos extra en la bajada veloz (troncos con borde rojo brillante)
	var mat_log_esc := StandardMaterial3D.new()
	mat_log_esc.albedo_color = Color(0.28, 0.14, 0.10)
	var mat_warn := StandardMaterial3D.new()
	mat_warn.albedo_color = Color(1.0, 0.30, 0.12)
	mat_warn.emission_enabled = true
	mat_warn.emission = Color(1.0, 0.26, 0.08)
	mat_warn.emission_energy_multiplier = 1.4

	for cfg in [
		{"pos": Vector3(-1.8, 9.6, -198.0)},
		{"pos": Vector3(1.8, 6.8, -210.0)},
		{"pos": Vector3(0.0, 3.8, -222.0)},
	]:
		var obs := Area3D.new()
		obs.position = cfg["pos"]
		var omi := MeshInstance3D.new()
		var ocm := CylinderMesh.new()
		ocm.top_radius = 0.50
		ocm.bottom_radius = 0.50
		ocm.height = 3.8
		ocm.material = mat_log_esc
		omi.mesh = ocm
		omi.rotation.z = PI * 0.5
		obs.add_child(omi)
		for sx in [-1.5, 1.5]:
			var band := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.54
			bcm.bottom_radius = 0.54
			bcm.height = 0.22
			bcm.material = mat_warn
			band.mesh = bcm
			band.rotation.z = PI * 0.5
			band.position.x = sx
			obs.add_child(band)
		var ocol := CollisionShape3D.new()
		var ocs := BoxShape3D.new()
		ocs.size = Vector3(3.8, 0.9, 0.9)
		ocol.shape = ocs
		obs.add_child(ocol)
		obs.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_respawn_at_checkpoint()
		)
		add_child(obs)
		_escape_obstacles.append(obs)


func _build_final_descent_scenery() -> void:
	# Enriquecer la gran bajada y la Meta Final con bosque iluminado, calabazas,
	# arcos dorados y 2 obstáculos finales para el Escape Nocturno.
	var fin := Node3D.new()
	fin.name = "FinalDescentScenery"
	add_child(fin)

	var mat_trunk := StandardMaterial3D.new()
	mat_trunk.albedo_color = Color(0.30, 0.19, 0.11)
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.96, 0.76, 0.20)
	mat_gold.metallic = 0.76
	mat_gold.roughness = 0.26
	var mat_lamp := StandardMaterial3D.new()
	mat_lamp.albedo_color = Color(1.0, 0.84, 0.36)
	mat_lamp.emission_enabled = true
	mat_lamp.emission = Color(1.0, 0.72, 0.20)
	mat_lamp.emission_energy_multiplier = 2.0
	var mat_pump := StandardMaterial3D.new()
	mat_pump.albedo_color = Color(0.95, 0.44, 0.08)
	mat_pump.emission_enabled = true
	mat_pump.emission = Color(0.95, 0.38, 0.06)
	mat_pump.emission_energy_multiplier = 0.45
	var mat_stem := StandardMaterial3D.new()
	mat_stem.albedo_color = Color(0.24, 0.46, 0.18)
	var leaf_cols := [Color(0.88, 0.40, 0.10), Color(0.76, 0.18, 0.14), Color(0.92, 0.68, 0.14)]

	# Bosque otoñal flanqueando la bajada y la Meta (troncos anclados al valle y = -14.0)
	for idx in range(9):
		var z := -166.0 - float(idx) * 10.5
		for side in [-1.0, 1.0]:
			var tx: float = side * (11.0 + float((idx * 3) % 5))
			var tr := MeshInstance3D.new()
			var trm := CylinderMesh.new()
			trm.top_radius = 0.28
			trm.bottom_radius = 0.56
			trm.height = 19.0
			trm.material = mat_trunk
			tr.mesh = trm
			tr.position = Vector3(tx, -4.5, z)
			fin.add_child(tr)

			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = leaf_cols[(idx + (0 if side < 0 else 1)) % 3]
			for blob in [Vector3(0, 5.2, 0), Vector3(1.1, 4.4, 0.55), Vector3(-1.0, 4.5, -0.5)]:
				var cr := MeshInstance3D.new()
				var crm := SphereMesh.new()
				crm.radius = (2.1 + float(idx % 2) * 0.45) if blob.y > 4.9 else 1.45
				crm.height = crm.radius * 1.55
				crm.radial_segments = 8
				crm.rings = 5
				crm.material = cmat
				cr.mesh = crm
				cr.position = Vector3(tx, 0.0, z) + blob
				fin.add_child(cr)

	# Farolas cálidas apoyadas exactamente sobre las barandas de la bajada
	for i in range(6):
		var rz := -190.0 - float(i) * 9.0
		var ry := lerpf(11.6, 0.4, float(i) / 5.0)
		for side in [-4.2, 4.2]:
			var post := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.11
			pm.bottom_radius = 0.15
			pm.height = 1.9
			pm.material = mat_trunk
			post.mesh = pm
			post.position = Vector3(side, ry + 0.95, rz)
			fin.add_child(post)
			var orb := MeshInstance3D.new()
			var om := SphereMesh.new()
			om.radius = 0.24
			om.height = 0.48
			om.material = mat_lamp
			orb.mesh = om
			orb.position = Vector3(side, ry + 2.0, rz)
			fin.add_child(orb)

	# 4 calabazas luminosas con tallo decorando la Cima del Arce
	for ppos in [
		Vector3(-4.2, 14.5, -172.0), Vector3(4.2, 14.5, -172.0),
		Vector3(-4.8, 14.5, -181.0), Vector3(4.8, 14.5, -181.0),
	]:
		var pk_c := MeshInstance3D.new()
		var pkm_c := SphereMesh.new()
		pkm_c.radius = 0.58
		pkm_c.height = 0.86
		pkm_c.material = mat_pump
		pk_c.mesh = pkm_c
		pk_c.position = ppos
		fin.add_child(pk_c)
		var st_c := MeshInstance3D.new()
		var stm_c := CylinderMesh.new()
		stm_c.top_radius = 0.07
		stm_c.bottom_radius = 0.10
		stm_c.height = 0.30
		stm_c.material = mat_stem
		st_c.mesh = stm_c
		st_c.position = ppos + Vector3(0.0, 0.48, 0.0)
		fin.add_child(st_c)

	# Calabazas luminosas decorando la explanada de la Meta Final
	for ppos in [
		Vector3(-5.2, 0.45, -238.0), Vector3(5.2, 0.45, -238.0),
		Vector3(-5.6, 0.45, -244.0), Vector3(5.6, 0.45, -244.0),
		Vector3(-4.6, 0.45, -250.0), Vector3(4.6, 0.45, -250.0),
	]:
		var pk := MeshInstance3D.new()
		var pkm := SphereMesh.new()
		pkm.radius = 0.62
		pkm.height = 0.92
		pkm.radial_segments = 10
		pkm.material = mat_pump
		pk.mesh = pkm
		pk.position = ppos
		fin.add_child(pk)
		var st := MeshInstance3D.new()
		var stm := CylinderMesh.new()
		stm.top_radius = 0.08
		stm.bottom_radius = 0.11
		stm.height = 0.34
		stm.material = mat_stem
		st.mesh = stm
		st.position = ppos + Vector3(0.0, 0.52, 0.0)
		fin.add_child(st)

	# 2 troncos deslizantes finales antes de la Meta para cerrar el Escape Nocturno
	var mat_log := StandardMaterial3D.new()
	mat_log.albedo_color = Color(0.36, 0.20, 0.12)
	for i in 2:
		var sz := -235.5 if i == 0 else -240.5
		var slog := Area3D.new()
		slog.position = Vector3(0.0, 0.68, sz)
		var smi := MeshInstance3D.new()
		var scm := CylinderMesh.new()
		scm.top_radius = 0.52
		scm.bottom_radius = 0.52
		scm.height = 3.2
		scm.material = mat_log
		smi.mesh = scm
		smi.rotation.z = PI * 0.5
		slog.add_child(smi)
		for sx in [-1.35, 1.35]:
			var band := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.56
			bcm.bottom_radius = 0.56
			bcm.height = 0.20
			bcm.material = mat_gold
			band.mesh = bcm
			band.rotation.z = PI * 0.5
			band.position.x = sx
			slog.add_child(band)
		var scol := CollisionShape3D.new()
		var scs := BoxShape3D.new()
		scs.size = Vector3(3.2, 0.9, 0.9)
		scol.shape = scs
		slog.add_child(scol)
		slog.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_respawn_at_checkpoint()
		)
		fin.add_child(slog)
		_sliding_logs.append({"node": slog, "phase": float(i) * PI, "speed": 1.85 + float(i) * 0.3})

	# Molino giratorio extra + 2 barreras bajas de salto justo antes de la Meta Final
	var mat_danger_f := StandardMaterial3D.new()
	mat_danger_f.albedo_color = Color(0.92, 0.22, 0.14)
	mat_danger_f.emission_enabled = true
	mat_danger_f.emission = Color(0.96, 0.26, 0.10)
	mat_danger_f.emission_energy_multiplier = 0.85

	var hub_f := MeshInstance3D.new()
	var hfm := CylinderMesh.new()
	hfm.top_radius = 0.45
	hfm.bottom_radius = 0.58
	hfm.height = 1.35
	hfm.material = mat_trunk
	hub_f.mesh = hfm
	hub_f.position = Vector3(0.0, 0.65, -238.0)
	fin.add_child(hub_f)

	var piv_f := Node3D.new()
	piv_f.position = Vector3(0.0, 0.72, -238.0)
	var bar_f := Area3D.new()
	var bf_mi := MeshInstance3D.new()
	var bf_cm := CylinderMesh.new()
	bf_cm.top_radius = 0.26
	bf_cm.bottom_radius = 0.26
	bf_cm.height = 9.0
	bf_cm.material = mat_danger_f
	bf_mi.mesh = bf_cm
	bf_mi.rotation.z = PI * 0.5
	bar_f.add_child(bf_mi)
	for sx in [-4.45, 4.45]:
		var bf_cap := MeshInstance3D.new()
		var bf_cm_cap := SphereMesh.new()
		bf_cm_cap.radius = 0.34
		bf_cm_cap.height = 0.68
		bf_cm_cap.material = mat_gold
		bf_cap.mesh = bf_cm_cap
		bf_cap.position.x = sx
		bar_f.add_child(bf_cap)
	var bf_col := CollisionShape3D.new()
	var bf_cs := BoxShape3D.new()
	bf_cs.size = Vector3(9.0, 0.55, 0.55)
	bf_col.shape = bf_cs
	bar_f.add_child(bf_col)
	bar_f.body_entered.connect(func(body: Node3D) -> void:
		if body == player and not _race_finished:
			_respawn_at_checkpoint()
	)
	piv_f.add_child(bar_f)
	fin.add_child(piv_f)
	_spin_bars.append(piv_f)

	for bcfg in [
		{"pos": Vector3(-2.6, 0.55, -233.5)},
		{"pos": Vector3(2.6, 0.55, -242.5)},
	]:
		var wall := StaticBody3D.new()
		wall.position = bcfg["pos"]
		var wmi := MeshInstance3D.new()
		var wbm := BoxMesh.new()
		wbm.size = Vector3(4.2, 1.05, 0.85)
		wbm.material = mat_log
		wmi.mesh = wbm
		wall.add_child(wmi)
		var wcol := CollisionShape3D.new()
		var wcs := BoxShape3D.new()
		wcs.size = Vector3(4.2, 1.05, 0.85)
		wcol.shape = wcs
		wall.add_child(wcol)
		fin.add_child(wall)

	# --- ALGO EXTRAÑO ANTES DE LA META: "EL GUARDIÁN DEL OJO" ---
	var guardian := Node3D.new()
	guardian.name = "StrangeEyeGuardian"
	guardian.position = Vector3(0.0, 6.8, -276.0)
	var orb_m := MeshInstance3D.new()
	var om_s := SphereMesh.new()
	om_s.radius = 1.65
	om_s.height = 3.3
	var mat_g := StandardMaterial3D.new()
	mat_g.albedo_color = Color(0.18, 0.06, 0.30)
	mat_g.emission_enabled = true
	mat_g.emission = Color(0.42, 0.12, 0.68)
	mat_g.emission_energy_multiplier = 1.2
	om_s.material = mat_g
	orb_m.mesh = om_s
	guardian.add_child(orb_m)

	# Pupila dorada brillante mirando hacia los corredores
	var iris := MeshInstance3D.new()
	var im := SphereMesh.new()
	im.radius = 0.62
	im.height = 1.24
	var mat_i := StandardMaterial3D.new()
	mat_i.albedo_color = Color(1.0, 0.86, 0.18)
	mat_i.emission_enabled = true
	mat_i.emission = Color(1.0, 0.72, 0.10)
	mat_i.emission_energy_multiplier = 2.8
	im.material = mat_i
	iris.mesh = im
	iris.position = Vector3(0.0, 0.0, -1.38)
	guardian.add_child(iris)

	var pupil := MeshInstance3D.new()
	var pm_e := SphereMesh.new()
	pm_e.radius = 0.28
	pm_e.height = 0.56
	var mat_p := StandardMaterial3D.new()
	mat_p.albedo_color = Color(0.04, 0.02, 0.06)
	pm_e.material = mat_p
	pupil.mesh = pm_e
	pupil.position = Vector3(0.0, 0.0, -1.82)
	guardian.add_child(pupil)

	# 2 anillos rúnicos girando en ejes opuestos alrededor del ojo
	for ri in 2:
		var ring_g := MeshInstance3D.new()
		var rtm_g := TorusMesh.new()
		rtm_g.inner_radius = 2.35 + float(ri) * 0.75
		rtm_g.outer_radius = 2.52 + float(ri) * 0.75
		var rmat_g := StandardMaterial3D.new()
		rmat_g.albedo_color = Color(0.28, 0.96, 0.82) if ri == 0 else Color(0.96, 0.34, 0.82)
		rmat_g.emission_enabled = true
		rmat_g.emission = rmat_g.albedo_color
		rmat_g.emission_energy_multiplier = 1.8
		rtm_g.material = rmat_g
		ring_g.mesh = rtm_g
		ring_g.rotation.x = 0.65 if ri == 0 else -0.65
		guardian.add_child(ring_g)
		_eye_rings.append(ring_g)

	fin.add_child(guardian)
	_eye_guardian = guardian


func _build_risk_reward_route() -> void:
	# Ruta alternativa elevada (riesgo/recompensa) al lado derecho (x = +7.8, z = -74 → -128)
	# Troncos más estrechos, 2 setas trampolín y 6 monedas doradas extra para bajar el tiempo.
	var rr := Node3D.new()
	rr.name = "RiskRewardRoute"
	add_child(rr)

	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.42, 0.24, 0.12)
	mat_wood.roughness = 0.84
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.98, 0.78, 0.20)
	mat_gold.metallic = 0.78
	mat_gold.roughness = 0.24
	mat_gold.emission_enabled = true
	mat_gold.emission = Color(0.95, 0.68, 0.12)
	mat_gold.emission_energy_multiplier = 0.6
	var mat_rock := StandardMaterial3D.new()
	mat_rock.albedo_color = Color(0.36, 0.26, 0.19)
	mat_rock.roughness = 0.92
	var mat_cap := StandardMaterial3D.new()
	mat_cap.albedo_color = Color(0.92, 0.26, 0.18)
	mat_cap.roughness = 0.45
	var mat_stem := StandardMaterial3D.new()
	mat_stem.albedo_color = Color(0.96, 0.90, 0.78)

	# Letrero señalando la ruta pro
	var sign_lbl := Label3D.new()
	sign_lbl.text = "⚡ RUTA RÁPIDA\n+MONEDAS ×2"
	sign_lbl.position = Vector3(6.8, 3.8, -73.0)
	sign_lbl.font_size = 44
	sign_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_lbl.modulate = Color(1.0, 0.90, 0.42)
	sign_lbl.outline_size = 10
	rr.add_child(sign_lbl)

	# 7 plataformas estrechas elevadas con columnas hasta el valle
	for i in range(7):
		var pz := -76.0 - float(i) * 8.2
		var py := 1.4 + sin(float(i) * 0.55) * 0.9
		var px := 7.6 + (1.2 if i % 2 == 0 else -0.4)
		var pad := StaticBody3D.new()
		pad.position = Vector3(px, py, pz)

		var pmi := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.top_radius = 1.65
		pcm.bottom_radius = 1.45
		pcm.height = 0.55
		pcm.radial_segments = 12
		pcm.material = mat_wood
		pmi.mesh = pcm
		pad.add_child(pmi)

		var rim := MeshInstance3D.new()
		var rtm := TorusMesh.new()
		rtm.inner_radius = 1.52
		rtm.outer_radius = 1.72
		rtm.material = mat_gold
		rim.mesh = rtm
		rim.position.y = 0.24
		pad.add_child(rim)

		var base := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 1.15
		bcm.bottom_radius = 0.55
		bcm.height = 15.8 + py
		bcm.radial_segments = 9
		bcm.material = mat_rock
		base.mesh = bcm
		base.position.y = -((15.8 + py) * 0.5) - 0.2
		pad.add_child(base)

		var pcol := CollisionShape3D.new()
		var pcs := CylinderShape3D.new()
		pcs.radius = 1.72
		pcs.height = 0.58
		pcol.shape = pcs
		pad.add_child(pcol)
		rr.add_child(pad)

		# Moneda dorada flotando sobre casi cada plataforma pro
		if i < 6:
			var c_area := Area3D.new()
			c_area.position = Vector3(px, py + 1.15, pz)
			var c_mi := MeshInstance3D.new()
			var c_cm := CylinderMesh.new()
			c_cm.top_radius = 0.45
			c_cm.bottom_radius = 0.45
			c_cm.height = 0.14
			c_cm.material = mat_gold
			c_mi.mesh = c_cm
			c_mi.rotation.x = PI * 0.5
			c_area.add_child(c_mi)
			var c_col := CollisionShape3D.new()
			var c_sp := SphereShape3D.new()
			c_sp.radius = 0.9
			c_col.shape = c_sp
			c_area.add_child(c_col)
			c_area.body_entered.connect(func(body: Node3D) -> void:
				if body == player and c_area.visible:
					_on_coin_picked(c_area)
			)
			rr.add_child(c_area)
			_spinning_coins.append(c_mi)

		# 2 setas trampolín de impulso al inicio y mitad de la ruta rápida
		if i == 0 or i == 3:
			var mush := Area3D.new()
			mush.position = Vector3(px, py + 0.30, pz)
			var st := MeshInstance3D.new()
			var sm := CylinderMesh.new()
			sm.top_radius = 0.26
			sm.bottom_radius = 0.34
			sm.height = 0.50
			sm.material = mat_stem
			st.mesh = sm
			st.position.y = 0.25
			mush.add_child(st)
			var cap := MeshInstance3D.new()
			var cm := SphereMesh.new()
			cm.radius = 0.72
			cm.height = 0.52
			cm.material = mat_cap
			cap.mesh = cm
			cap.position.y = 0.54
			mush.add_child(cap)
			var mcol := CollisionShape3D.new()
			var mcs := CylinderShape3D.new()
			mcs.radius = 0.85
			mcs.height = 0.8
			mcol.shape = mcs
			mcol.position.y = 0.5
			mush.add_child(mcol)
			mush.body_entered.connect(func(body: Node3D) -> void:
				if body == player:
					player.velocity.y = 8.4
					player.apply_speed_boost(1.45, 1.8)
					_play_sfx("jump")
			)
			rr.add_child(mush)


func _build_autumn_slide_challenges() -> void:
	# Desafíos para esquivar en el Tobogán de Otoño (bajada z = -184 → -236):
	# 2 troncos péndulo colgantes de arcos de madera + puertas slalom y luciérnagas cálidas.
	var sl := Node3D.new()
	sl.name = "AutumnSlideChallenges"
	add_child(sl)

	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.36, 0.20, 0.12)
	mat_wood.roughness = 0.84
	var mat_warn := StandardMaterial3D.new()
	mat_warn.albedo_color = Color(0.95, 0.24, 0.14)
	mat_warn.emission_enabled = true
	mat_warn.emission = Color(1.0, 0.22, 0.10)
	mat_warn.emission_energy_multiplier = 1.2
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.98, 0.78, 0.20)
	mat_gold.metallic = 0.75
	mat_gold.roughness = 0.25

	for idx in 2:
		var pz := -202.0 if idx == 0 else -218.0
		var py := lerpf(13.6, 0.0, (-pz - 184.0) / 52.0)

		# Arco de soporte del péndulo
		for side in [-4.5, 4.5]:
			var post := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.22
			pm.bottom_radius = 0.30
			pm.height = 6.2
			pm.material = mat_wood
			post.mesh = pm
			post.position = Vector3(side, py + 2.8, pz)
			sl.add_child(post)

		var beam := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(9.6, 0.42, 0.42)
		bbm.material = mat_wood
		beam.mesh = bbm
		beam.position = Vector3(0.0, py + 5.75, pz)
		sl.add_child(beam)

		# Pivote colgante que oscila lateralmente sobre la bajada
		var pivot := Node3D.new()
		pivot.position = Vector3(0.0, py + 5.55, pz)
		var rope := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.07
		rm.bottom_radius = 0.07
		rm.height = 4.2
		rm.material = mat_gold
		rope.mesh = rm
		rope.position.y = -2.1
		pivot.add_child(rope)

		var hazard := Area3D.new()
		hazard.position = Vector3(0.0, -4.25, 0.0)
		var hmi := MeshInstance3D.new()
		var hcm := CylinderMesh.new()
		hcm.top_radius = 0.62
		hcm.bottom_radius = 0.62
		hcm.height = 2.6
		hcm.material = mat_warn
		hmi.mesh = hcm
		hmi.rotation.z = PI * 0.5
		hazard.add_child(hmi)
		var hcol := CollisionShape3D.new()
		var hcs := BoxShape3D.new()
		hcs.size = Vector3(2.6, 1.1, 1.1)
		hcol.shape = hcs
		hazard.add_child(hcol)
		hazard.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_apply_pendulum_push(pivot, 1.65 + float(idx) * 0.25, float(idx) * PI)
		)
		pivot.add_child(hazard)
		sl.add_child(pivot)
		_pendulum_logs.append({"node": pivot, "phase": float(idx) * PI, "speed": 1.65 + float(idx) * 0.25})

	# Luciérnagas/brasas doradas flotando sobre el tobogán
	var fireflies := CPUParticles3D.new()
	fireflies.position = Vector3(0.0, 7.5, -210.0)
	fireflies.amount = 34
	fireflies.lifetime = 4.2
	fireflies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fireflies.emission_box_extents = Vector3(7.5, 4.5, 26.0)
	fireflies.direction = Vector3(0.0, 1.0, 0.0)
	fireflies.spread = 180.0
	fireflies.initial_velocity_min = 0.35
	fireflies.initial_velocity_max = 0.95
	fireflies.gravity = Vector3.ZERO
	var fbm := SphereMesh.new()
	fbm.radius = 0.10
	fbm.height = 0.20
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(1.0, 0.88, 0.35)
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.78, 0.20)
	fmat.emission_energy_multiplier = 2.6
	fbm.material = fmat
	fireflies.mesh = fbm
	sl.add_child(fireflies)


func _build_final_gauntlet_before_finish() -> void:
	# Desafío Final antes de la Meta (z = -245 → -281):
	# Slalom de 3 troncos deslizantes, turbo, 2 molinos con topes dorados,
	# setas de salto sobre valla de madera con arco de monedas y péndulo guardián final.
	var fg := Node3D.new()
	fg.name = "FinalGauntlet"
	add_child(fg)

	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.36, 0.20, 0.12)
	mat_wood.roughness = 0.84
	var mat_stone := StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.46, 0.36, 0.28)
	mat_stone.roughness = 0.88
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.98, 0.78, 0.20)
	mat_gold.metallic = 0.78
	mat_gold.roughness = 0.24
	mat_gold.emission_enabled = true
	mat_gold.emission = Color(0.95, 0.68, 0.12)
	mat_gold.emission_energy_multiplier = 0.65
	var mat_danger := StandardMaterial3D.new()
	mat_danger.albedo_color = Color(0.92, 0.22, 0.14)
	mat_danger.emission_enabled = true
	mat_danger.emission = Color(1.0, 0.24, 0.10)
	mat_danger.emission_energy_multiplier = 1.15
	var mat_lamp := StandardMaterial3D.new()
	mat_lamp.albedo_color = Color(1.0, 0.84, 0.36)
	mat_lamp.emission_enabled = true
	mat_lamp.emission = Color(1.0, 0.72, 0.20)
	mat_lamp.emission_energy_multiplier = 2.0
	var mat_cap := StandardMaterial3D.new()
	mat_cap.albedo_color = Color(0.92, 0.26, 0.18)
	mat_cap.roughness = 0.45
	var mat_stem := StandardMaterial3D.new()
	mat_stem.albedo_color = Color(0.96, 0.90, 0.78)

	# Farolas a ambos lados de la recta final (muy útiles en el Escape Nocturno)
	for gz in [-246.0, -256.0, -266.0, -276.0]:
		for side in [-6.35, 6.35]:
			var post := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.12
			pm.bottom_radius = 0.16
			pm.height = 2.1
			pm.material = mat_wood
			post.mesh = pm
			post.position = Vector3(side, 1.05, gz)
			fg.add_child(post)
			var orb := MeshInstance3D.new()
			var om := SphereMesh.new()
			om.radius = 0.26
			om.height = 0.52
			om.material = mat_lamp
			orb.mesh = om
			orb.position = Vector3(side, 2.25, gz)
			fg.add_child(orb)

	# 1. Slalom de 3 troncos deslizantes rápidos
	for i in 3:
		var sz := -246.0 - float(i) * 5.2
		var slog := Area3D.new()
		slog.position = Vector3(0.0, 0.70, sz)
		var smi := MeshInstance3D.new()
		var scm := CylinderMesh.new()
		scm.top_radius = 0.52
		scm.bottom_radius = 0.52
		scm.height = 3.4
		scm.material = mat_wood
		smi.mesh = scm
		smi.rotation.z = PI * 0.5
		slog.add_child(smi)
		for sx in [-1.4, 1.4]:
			var band := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.56
			bcm.bottom_radius = 0.56
			bcm.height = 0.20
			bcm.material = mat_danger
			band.mesh = bcm
			band.rotation.z = PI * 0.5
			band.position.x = sx
			slog.add_child(band)
		var scol := CollisionShape3D.new()
		var scs := BoxShape3D.new()
		scs.size = Vector3(3.4, 0.95, 0.95)
		scol.shape = scs
		slog.add_child(scol)
		slog.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_respawn_at_checkpoint()
		)
		fg.add_child(slog)
		_sliding_logs.append({"node": slog, "phase": float(i) * 2.1, "speed": 1.9 + float(i) * 0.25})

	# Turbo chevron en mitad del slalom para dar impulso hacia los molinos
	var turbo := Area3D.new()
	turbo.position = Vector3(0.0, 0.08, -254.0)
	_decorate_turbo_pad(turbo, 3.4, 4.0, mat_stone, mat_gold, mat_gold)
	var t_col := CollisionShape3D.new()
	var t_cs := BoxShape3D.new()
	t_cs.size = Vector3(3.4, 1.2, 4.0)
	t_col.shape = t_cs
	turbo.add_child(t_col)
	turbo.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			player.apply_speed_boost(1.65, 2.2)
			_play_sfx("jump")
			hud.set_objective("🔥 ¡Turbo Final!")
	)
	fg.add_child(turbo)

	# 2. Dos molinos giratorios en fila con topes dorados
	for bz in [-262.0, -267.0]:
		var hub := MeshInstance3D.new()
		var hcm := CylinderMesh.new()
		hcm.top_radius = 0.45
		hcm.bottom_radius = 0.58
		hcm.height = 1.35
		hcm.material = mat_stone
		hub.mesh = hcm
		hub.position = Vector3(0.0, 0.65, bz)
		fg.add_child(hub)

		var piv := Node3D.new()
		piv.position = Vector3(0.0, 0.72, bz)
		var bar := Area3D.new()
		var bar_mi := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 0.25
		bcm.bottom_radius = 0.25
		bcm.height = 10.6
		bcm.material = mat_danger
		bar_mi.mesh = bcm
		bar_mi.rotation.z = PI * 0.5
		bar.add_child(bar_mi)
		for sx in [-5.25, 5.25]:
			var cap := MeshInstance3D.new()
			var scm_c := SphereMesh.new()
			scm_c.radius = 0.36
			scm_c.height = 0.72
			scm_c.material = mat_gold
			cap.mesh = scm_c
			cap.position.x = sx
			bar.add_child(cap)
		var bcol := CollisionShape3D.new()
		var bcs := BoxShape3D.new()
		bcs.size = Vector3(10.6, 0.55, 0.55)
		bcol.shape = bcs
		bar.add_child(bcol)
		bar.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_respawn_at_checkpoint()
		)
		piv.add_child(bar)
		fg.add_child(piv)
		_spin_bars.append(piv)

	# 3. Par de setas trampolín para saltar una barrera de madera con arco de 3 monedas
	for mx in [-2.8, 2.8]:
		var mush := Area3D.new()
		mush.position = Vector3(mx, 0.0, -270.8)
		var st := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.32
		sm.bottom_radius = 0.42
		sm.height = 0.62
		sm.material = mat_stem
		st.mesh = sm
		st.position.y = 0.31
		mush.add_child(st)
		var cap := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 0.86
		cm.height = 0.64
		cm.material = mat_cap
		cap.mesh = cm
		cap.position.y = 0.66
		mush.add_child(cap)
		var mcol := CollisionShape3D.new()
		var mcs := CylinderShape3D.new()
		mcs.radius = 0.96
		mcs.height = 0.95
		mcol.shape = mcs
		mcol.position.y = 0.65
		mush.add_child(mcol)
		mush.body_entered.connect(func(body: Node3D) -> void:
			if body == player:
				player.velocity.y = 7.8
				_play_sfx("jump")
				var tw := create_tween()
				tw.tween_property(cap, "scale", Vector3(1.22, 0.72, 1.22), 0.08)
				tw.tween_property(cap, "scale", Vector3.ONE, 0.18)
		)
		fg.add_child(mush)

	var gate := StaticBody3D.new()
	gate.position = Vector3(0.0, 0.82, -273.5)
	var gmi := MeshInstance3D.new()
	var gbm := BoxMesh.new()
	gbm.size = Vector3(12.2, 1.64, 0.9)
	gbm.material = mat_wood
	gmi.mesh = gbm
	gate.add_child(gmi)
	var gcol := CollisionShape3D.new()
	var gcs := BoxShape3D.new()
	gcs.size = Vector3(12.2, 1.64, 0.9)
	gcol.shape = gcs
	gate.add_child(gcol)
	fg.add_child(gate)

	for cx in [-2.6, 0.0, 2.6]:
		var c_area := Area3D.new()
		c_area.position = Vector3(cx, 3.0, -273.5)
		var c_mi := MeshInstance3D.new()
		var c_cm := CylinderMesh.new()
		c_cm.top_radius = 0.45
		c_cm.bottom_radius = 0.45
		c_cm.height = 0.14
		c_cm.material = mat_gold
		c_mi.mesh = c_cm
		c_mi.rotation.x = PI * 0.5
		c_area.add_child(c_mi)
		var c_col := CollisionShape3D.new()
		var c_sp := SphereShape3D.new()
		c_sp.radius = 0.9
		c_col.shape = c_sp
		c_area.add_child(c_col)
		c_area.body_entered.connect(func(body: Node3D) -> void:
			if body == player and c_area.visible:
				_on_coin_picked(c_area)
		)
		fg.add_child(c_area)
		_spinning_coins.append(c_mi)

	# 4. Péndulo guardián final justo delante del Arco de la Meta (z = -277.8)
	for side in [-5.8, 5.8]:
		var pp := MeshInstance3D.new()
		var ppm := CylinderMesh.new()
		ppm.top_radius = 0.28
		ppm.bottom_radius = 0.36
		ppm.height = 6.2
		ppm.material = mat_stone
		pp.mesh = ppm
		pp.position = Vector3(side, 3.1, -277.8)
		fg.add_child(pp)
	var beam_p := MeshInstance3D.new()
	var bpm := BoxMesh.new()
	bpm.size = Vector3(12.2, 0.46, 0.46)
	bpm.material = mat_wood
	beam_p.mesh = bpm
	beam_p.position = Vector3(0.0, 6.0, -277.8)
	fg.add_child(beam_p)

	var piv_p := Node3D.new()
	piv_p.position = Vector3(0.0, 5.8, -277.8)
	var rope := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.08
	rm.bottom_radius = 0.08
	rm.height = 4.6
	rm.material = mat_gold
	rope.mesh = rm
	rope.position.y = -2.3
	piv_p.add_child(rope)

	var haz_p := Area3D.new()
	haz_p.position = Vector3(0.0, -4.65, 0.0)
	var hp_mi := MeshInstance3D.new()
	var hp_cm := CylinderMesh.new()
	hp_cm.top_radius = 0.68
	hp_cm.bottom_radius = 0.68
	hp_cm.height = 3.0
	hp_cm.material = mat_danger
	hp_mi.mesh = hp_cm
	hp_mi.rotation.z = PI * 0.5
	haz_p.add_child(hp_mi)
	var hp_col := CollisionShape3D.new()
	var hp_cs := BoxShape3D.new()
	hp_cs.size = Vector3(3.0, 1.2, 1.2)
	hp_col.shape = hp_cs
	haz_p.add_child(hp_col)
	haz_p.body_entered.connect(func(body: Node3D) -> void:
		if body == player and not _race_finished:
			_apply_pendulum_push(piv_p, 1.85, 0.9)
	)
	piv_p.add_child(haz_p)
	fg.add_child(piv_p)
	_pendulum_logs.append({"node": piv_p, "phase": 0.9, "speed": 1.85})


func _build_extended_maple_valley() -> void:
	# Nueva etapa épica: "El Valle de los Puentes de Arce" (z = -282 → -352)
	# Checkpoint 4, 4 islas circulares en zig-zag con monedas y Gran Puente Final con obstáculos.
	var ev := Node3D.new()
	ev.name = "ExtendedMapleValley"
	add_child(ev)

	var mat_stone := StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.50, 0.39, 0.29)
	mat_stone.roughness = 0.86
	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.38, 0.22, 0.12)
	mat_wood.roughness = 0.84
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.98, 0.78, 0.20)
	mat_gold.metallic = 0.78
	mat_gold.roughness = 0.24
	mat_gold.emission_enabled = true
	mat_gold.emission = Color(0.95, 0.68, 0.12)
	mat_gold.emission_energy_multiplier = 0.65
	var mat_danger := StandardMaterial3D.new()
	mat_danger.albedo_color = Color(0.92, 0.22, 0.14)
	mat_danger.emission_enabled = true
	mat_danger.emission = Color(1.0, 0.24, 0.10)
	mat_danger.emission_energy_multiplier = 1.15
	var mat_lamp := StandardMaterial3D.new()
	mat_lamp.albedo_color = Color(1.0, 0.84, 0.36)
	mat_lamp.emission_enabled = true
	mat_lamp.emission = Color(1.0, 0.72, 0.20)
	mat_lamp.emission_energy_multiplier = 2.0
	var mat_cap := StandardMaterial3D.new()
	mat_cap.albedo_color = Color(0.92, 0.26, 0.18)
	mat_cap.roughness = 0.45
	var mat_stem := StandardMaterial3D.new()
	mat_stem.albedo_color = Color(0.96, 0.90, 0.78)
	var leaf_cols := [Color(0.88, 0.40, 0.10), Color(0.76, 0.18, 0.14), Color(0.92, 0.68, 0.14)]

	# 1. Checkpoint 4 en z = -284
	var cp4 := Area3D.new()
	cp4.position = Vector3(0.0, 1.2, -284.0)
	var cp_col := CollisionShape3D.new()
	var cp_bs := BoxShape3D.new()
	cp_bs.size = Vector3(11.0, 3.0, 3.8)
	cp_col.shape = cp_bs
	cp4.add_child(cp_col)
	var cp_pad := MeshInstance3D.new()
	var cp_pm := CylinderMesh.new()
	cp_pm.top_radius = 2.8
	cp_pm.bottom_radius = 2.9
	cp_pm.height = 0.14
	cp_pm.radial_segments = 16
	cp_pm.material = mat_gold
	cp_pad.mesh = cp_pm
	cp_pad.position.y = -1.12
	cp4.add_child(cp_pad)
	var cp_lbl := Label3D.new()
	cp_lbl.text = "★ CHECKPOINT 4 · VALLE FINAL ★"
	cp_lbl.position = Vector3(0.0, 1.5, 0.0)
	cp_lbl.font_size = 52
	cp_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cp_lbl.modulate = Color(1.0, 0.94, 0.72)
	cp_lbl.outline_size = 12
	cp4.add_child(cp_lbl)
	cp4.body_entered.connect(func(body: Node3D) -> void:
		if body == player and not _race_finished:
			_current_checkpoint = Vector3(0.0, 1.2, -284.0)
			_play_sfx("collect")
			hud.set_objective("★ ¡Checkpoint 4 guardado! ¡Último tramo!")
	)
	ev.add_child(cp4)

	# 2. 4 Islas Flotantes circulares en zig-zag (z = -292 → -313)
	var islands := [
		Vector3(-3.2, 0.2, -293.0),
		Vector3(3.2, 0.5, -300.0),
		Vector3(-2.6, 0.8, -307.0),
		Vector3(2.4, 0.4, -314.0),
	]
	for i in islands.size():
		var ipos: Vector3 = islands[i]
		var isl := StaticBody3D.new()
		isl.position = ipos
		var top_m := MeshInstance3D.new()
		var tcm := CylinderMesh.new()
		tcm.top_radius = 2.7
		tcm.bottom_radius = 2.35
		tcm.height = 0.85
		tcm.radial_segments = 16
		tcm.material = mat_stone
		top_m.mesh = tcm
		isl.add_child(top_m)
		var rim := MeshInstance3D.new()
		var rtm := TorusMesh.new()
		rtm.inner_radius = 2.52
		rtm.outer_radius = 2.78
		rtm.material = mat_gold
		rim.mesh = rtm
		rim.position.y = 0.36
		isl.add_child(rim)
		var base := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 2.0
		bcm.bottom_radius = 0.95
		bcm.height = 15.5
		bcm.radial_segments = 10
		bcm.material = mat_wood
		base.mesh = bcm
		base.position.y = -7.8
		isl.add_child(base)
		var icol := CollisionShape3D.new()
		var ics := CylinderShape3D.new()
		ics.radius = 2.78
		ics.height = 0.88
		icol.shape = ics
		isl.add_child(icol)
		ev.add_child(isl)

		# Moneda dorada flotando sobre cada isla
		var c_area := Area3D.new()
		c_area.position = ipos + Vector3(0.0, 1.35, 0.0)
		var c_mi := MeshInstance3D.new()
		var c_cm := CylinderMesh.new()
		c_cm.top_radius = 0.45
		c_cm.bottom_radius = 0.45
		c_cm.height = 0.14
		c_cm.material = mat_gold
		c_mi.mesh = c_cm
		c_mi.rotation.x = PI * 0.5
		c_area.add_child(c_mi)
		var c_col := CollisionShape3D.new()
		var c_sp := SphereShape3D.new()
		c_sp.radius = 0.9
		c_col.shape = c_sp
		c_area.add_child(c_col)
		c_area.body_entered.connect(func(body: Node3D) -> void:
			if body == player and c_area.visible:
				_on_coin_picked(c_area)
		)
		ev.add_child(c_area)
		_spinning_coins.append(c_mi)

	# 3. Gran Puente Final de Madera (z = -318 → -358, 13m ancho)
	var bridge := StaticBody3D.new()
	bridge.position = Vector3(0.0, -0.5, -338.0)
	var bmi := MeshInstance3D.new()
	var bbm := BoxMesh.new()
	bbm.size = Vector3(13.0, 1.0, 40.0)
	bbm.material = mat_stone
	bmi.mesh = bbm
	bridge.add_child(bmi)
	var bcol := CollisionShape3D.new()
	var bcs := BoxShape3D.new()
	bcs.size = Vector3(13.0, 1.0, 40.0)
	bcol.shape = bcs
	bridge.add_child(bcol)
	ev.add_child(bridge)

	for side in [-6.35, 6.35]:
		var rail := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(0.32, 0.72, 40.0)
		rbm.material = mat_wood
		rail.mesh = rbm
		rail.position = Vector3(side, 0.36, -338.0)
		ev.add_child(rail)

		for idx in range(4):
			var gz := -322.0 - float(idx) * 10.0
			var post := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.12
			pm.bottom_radius = 0.16
			pm.height = 2.1
			pm.material = mat_wood
			post.mesh = pm
			post.position = Vector3(side, 1.05, gz)
			ev.add_child(post)
			var orb := MeshInstance3D.new()
			var om := SphereMesh.new()
			om.radius = 0.26
			om.height = 0.52
			om.material = mat_lamp
			orb.mesh = om
			orb.position = Vector3(side, 2.25, gz)
			ev.add_child(orb)

			# Árboles otoñales frondosos a los costados del Valle Final
			var tx: float = signf(side) * 10.8
			var tr := MeshInstance3D.new()
			var trm := CylinderMesh.new()
			trm.top_radius = 0.28
			trm.bottom_radius = 0.54
			trm.height = 19.0
			trm.material = mat_wood
			tr.mesh = trm
			tr.position = Vector3(tx, -4.5, gz)
			ev.add_child(tr)
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = leaf_cols[(idx + (0 if side < 0.0 else 1)) % 3]
			for blob in [Vector3(0, 5.2, 0), Vector3(1.1, 4.4, 0.5), Vector3(-1.0, 4.5, -0.45)]:
				var cr := MeshInstance3D.new()
				var crm := SphereMesh.new()
				crm.radius = 2.15 if blob.y > 4.9 else 1.45
				crm.height = crm.radius * 1.55
				crm.radial_segments = 8
				crm.rings = 5
				crm.material = cmat
				cr.mesh = crm
				cr.position = Vector3(tx, 0.0, gz) + blob
				ev.add_child(cr)

	# 2 Turbos chevron en el Gran Puente Final
	for tz in [-322.0, -338.0]:
		var turbo := Area3D.new()
		turbo.position = Vector3(0.0, 0.08, tz)
		_decorate_turbo_pad(turbo, 3.4, 4.0, mat_stone, mat_gold, mat_gold)
		var t_col := CollisionShape3D.new()
		var t_cs := BoxShape3D.new()
		t_cs.size = Vector3(3.4, 1.2, 4.0)
		t_col.shape = t_cs
		turbo.add_child(t_col)
		turbo.body_entered.connect(func(body: Node3D) -> void:
			if body == player:
				player.apply_speed_boost(1.70, 2.2)
				_play_sfx("jump")
				hud.set_objective("🔥 ¡Sprint Final del Valle!")
		)
		ev.add_child(turbo)

	# 2 Molinos giratorios + 1 péndulo gigante + seta de salto final
	for bz in [-328.0, -342.0]:
		var hub := MeshInstance3D.new()
		var hcm := CylinderMesh.new()
		hcm.top_radius = 0.45
		hcm.bottom_radius = 0.58
		hcm.height = 1.35
		hcm.material = mat_stone
		hub.mesh = hcm
		hub.position = Vector3(0.0, 0.65, bz)
		ev.add_child(hub)
		var piv := Node3D.new()
		piv.position = Vector3(0.0, 0.72, bz)
		var bar := Area3D.new()
		var bar_mi := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 0.25
		bcm.bottom_radius = 0.25
		bcm.height = 10.6
		bcm.material = mat_danger
		bar_mi.mesh = bcm
		bar_mi.rotation.z = PI * 0.5
		bar.add_child(bar_mi)
		for sx in [-5.25, 5.25]:
			var cap := MeshInstance3D.new()
			var scm_c := SphereMesh.new()
			scm_c.radius = 0.36
			scm_c.height = 0.72
			scm_c.material = mat_gold
			cap.mesh = scm_c
			cap.position.x = sx
			bar.add_child(cap)
		var br_col := CollisionShape3D.new()
		var br_cs := BoxShape3D.new()
		br_cs.size = Vector3(10.6, 0.55, 0.55)
		br_col.shape = br_cs
		bar.add_child(br_col)
		bar.body_entered.connect(func(body: Node3D) -> void:
			if body == player and not _race_finished:
				_respawn_at_checkpoint()
		)
		piv.add_child(bar)
		ev.add_child(piv)
		_spin_bars.append(piv)

	# Seta trampolín central + muro bajo de salto en z = -346.5
	var mush := Area3D.new()
	mush.position = Vector3(0.0, 0.0, -345.0)
	var st := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.34
	sm.bottom_radius = 0.44
	sm.height = 0.62
	sm.material = mat_stem
	st.mesh = sm
	st.position.y = 0.31
	mush.add_child(st)
	var cap := MeshInstance3D.new()
	var cm := SphereMesh.new()
	cm.radius = 0.90
	cm.height = 0.64
	cm.material = mat_cap
	cap.mesh = cm
	cap.position.y = 0.66
	mush.add_child(cap)
	var mcol := CollisionShape3D.new()
	var mcs := CylinderShape3D.new()
	mcs.radius = 1.0
	mcs.height = 0.95
	mcol.shape = mcs
	mcol.position.y = 0.65
	mush.add_child(mcol)
	mush.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			player.velocity.y = 8.0
			_play_sfx("jump")
			var tw := create_tween()
			tw.tween_property(cap, "scale", Vector3(1.22, 0.72, 1.22), 0.08)
			tw.tween_property(cap, "scale", Vector3.ONE, 0.18)
	)
	ev.add_child(mush)

	var gate := StaticBody3D.new()
	gate.position = Vector3(0.0, 0.80, -347.5)
	var gmi := MeshInstance3D.new()
	var gbm := BoxMesh.new()
	gbm.size = Vector3(12.2, 1.60, 0.9)
	gbm.material = mat_wood
	gmi.mesh = gbm
	gate.add_child(gmi)
	var gcol := CollisionShape3D.new()
	var gcs := BoxShape3D.new()
	gcs.size = Vector3(12.2, 1.60, 0.9)
	gcol.shape = gcs
	gate.add_child(gcol)
	ev.add_child(gate)

	# Péndulo guardián en z = -334.0
	for side in [-5.8, 5.8]:
		var pp := MeshInstance3D.new()
		var ppm := CylinderMesh.new()
		ppm.top_radius = 0.28
		ppm.bottom_radius = 0.36
		ppm.height = 6.2
		ppm.material = mat_stone
		pp.mesh = ppm
		pp.position = Vector3(side, 3.1, -334.0)
		ev.add_child(pp)
	var beam_p := MeshInstance3D.new()
	var bpm := BoxMesh.new()
	bpm.size = Vector3(12.2, 0.46, 0.46)
	bpm.material = mat_wood
	beam_p.mesh = bpm
	beam_p.position = Vector3(0.0, 6.0, -334.0)
	ev.add_child(beam_p)
	var piv_p := Node3D.new()
	piv_p.position = Vector3(0.0, 5.8, -334.0)
	var rope := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.08
	rm.bottom_radius = 0.08
	rm.height = 4.6
	rm.material = mat_gold
	rope.mesh = rm
	rope.position.y = -2.3
	piv_p.add_child(rope)
	var haz_p := Area3D.new()
	haz_p.position = Vector3(0.0, -4.65, 0.0)
	var hp_mi := MeshInstance3D.new()
	var hp_cm := CylinderMesh.new()
	hp_cm.top_radius = 0.68
	hp_cm.bottom_radius = 0.68
	hp_cm.height = 3.0
	hp_cm.material = mat_danger
	hp_mi.mesh = hp_cm
	hp_mi.rotation.z = PI * 0.5
	haz_p.add_child(hp_mi)
	var hp_col := CollisionShape3D.new()
	var hp_cs := BoxShape3D.new()
	hp_cs.size = Vector3(3.0, 1.2, 1.2)
	hp_col.shape = hp_cs
	haz_p.add_child(hp_col)
	haz_p.body_entered.connect(func(body: Node3D) -> void:
		if body == player and not _race_finished:
			_apply_pendulum_push(piv_p, 1.75, 1.6)
	)
	piv_p.add_child(haz_p)
	ev.add_child(piv_p)
	_pendulum_logs.append({"node": piv_p, "phase": 1.6, "speed": 1.75})


func _build_rich_autumn_landmarks() -> void:
	# Enriquecer el paisaje alrededor para eliminar el vacío:
	# 2 molinos de viento otoñales, arcos de ruinas de piedra y farolillos flotantes en el valle.
	var lm := Node3D.new()
	lm.name = "AutumnLandmarks"
	add_child(lm)

	var mat_stone := StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.46, 0.36, 0.28)
	mat_stone.roughness = 0.90
	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.36, 0.22, 0.12)
	mat_wood.roughness = 0.86
	var mat_sail := StandardMaterial3D.new()
	mat_sail.albedo_color = Color(0.96, 0.88, 0.72)
	mat_sail.roughness = 0.78
	var mat_lantern := StandardMaterial3D.new()
	mat_lantern.albedo_color = Color(1.0, 0.82, 0.34)
	mat_lantern.emission_enabled = true
	mat_lantern.emission = Color(1.0, 0.66, 0.16)
	mat_lantern.emission_energy_multiplier = 2.2

	# 2 Molinos de viento gigantes en las colinas laterales
	for cfg in [
		{"pos": Vector3(-34.0, -14.0, -96.0), "ry": 0.48},
		{"pos": Vector3(36.0, -14.0, -162.0), "ry": -0.52},
	]:
		var wm := Node3D.new()
		wm.position = cfg["pos"]
		wm.rotation.y = float(cfg["ry"])
		var tower := MeshInstance3D.new()
		var tcm := CylinderMesh.new()
		tcm.top_radius = 2.8
		tcm.bottom_radius = 4.6
		tcm.height = 24.0
		tcm.radial_segments = 12
		tcm.material = mat_stone
		tower.mesh = tcm
		tower.position.y = 12.0
		wm.add_child(tower)

		var roof := MeshInstance3D.new()
		var rcm := CylinderMesh.new()
		rcm.top_radius = 0.2
		rcm.bottom_radius = 3.6
		rcm.height = 5.5
		rcm.radial_segments = 12
		rcm.material = mat_wood
		roof.mesh = rcm
		roof.position.y = 26.5
		wm.add_child(roof)

		var hub := Node3D.new()
		hub.position = Vector3(0.0, 21.5, 3.2)
		for b_i in 4:
			var arm := MeshInstance3D.new()
			var abm := BoxMesh.new()
			abm.size = Vector3(1.8, 10.5, 0.25)
			abm.material = mat_sail
			arm.mesh = abm
			arm.rotation.z = float(b_i) * (PI * 0.5)
			arm.position = Vector3(sin(float(b_i) * (PI * 0.5)) * 5.2, cos(float(b_i) * (PI * 0.5)) * 5.2, 0.0)
			hub.add_child(arm)
		wm.add_child(hub)
		_windmill_sails.append(hub)
		lm.add_child(wm)

	# 4 Arcos de ruinas antiguas flanqueando el recorrido
	for rpos in [
		Vector3(-22.0, -14.0, -48.0),
		Vector3(24.0, -14.0, -118.0),
		Vector3(-24.0, -14.0, -198.0),
		Vector3(22.0, -14.0, -234.0),
	]:
		var arch := Node3D.new()
		arch.position = rpos
		arch.rotation.y = 0.35 if rpos.x < 0.0 else -0.35
		for sx in [-4.0, 4.0]:
			var col := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.9
			cm.bottom_radius = 1.25
			cm.height = 18.0
			cm.radial_segments = 8
			cm.material = mat_stone
			col.mesh = cm
			col.position = Vector3(sx, 9.0, 0.0)
			arch.add_child(col)
		var top := MeshInstance3D.new()
		var tbm := BoxMesh.new()
		tbm.size = Vector3(10.2, 1.8, 2.2)
		tbm.material = mat_stone
		top.mesh = tbm
		top.position.y = 18.2
		arch.add_child(top)
		lm.add_child(arch)

	# 16 farolillos celestiales flotando suavemente por el horizonte
	for i in range(16):
		var side := -1.0 if i % 2 == 0 else 1.0
		var lpos := Vector3(side * (16.0 + float((i * 5) % 24)), 4.0 + float(i % 5) * 3.5, -10.0 - float(i) * 15.0)
		var ln := MeshInstance3D.new()
		var lbm := CylinderMesh.new()
		lbm.top_radius = 0.45
		lbm.bottom_radius = 0.35
		lbm.height = 0.95
		lbm.radial_segments = 8
		lbm.material = mat_lantern
		ln.mesh = lbm
		ln.position = lpos
		lm.add_child(ln)
		_sky_lanterns.append({"node": ln, "base_y": lpos.y, "phase": float(i) * 0.9})


func _build_progress_bar_ui() -> void:
	if is_instance_valid(_progress_layer):
		return
	var layer := CanvasLayer.new()
	layer.layer = 12
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_TOP_WIDE)
	cc.offset_top = 100.0
	cc.offset_bottom = 146.0
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 42)
	var cst := StyleBoxFlat.new()
	cst.bg_color = Color(0.98, 0.95, 0.89, 0.94)
	cst.set_border_width_all(2)
	cst.border_color = Color(0.79, 0.60, 0.23, 0.95)
	cst.set_corner_radius_all(14)
	cst.shadow_color = Color(0.18, 0.10, 0.04, 0.22)
	cst.shadow_size = 6
	cst.shadow_offset = Vector2(0, 2)
	cst.content_margin_left = 18
	cst.content_margin_right = 18
	cst.content_margin_top = 5
	cst.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", cst)
	cc.add_child(card)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(hb)

	var bar_w := 340.0
	var bar_wrap := Control.new()
	bar_wrap.custom_minimum_size = Vector2(bar_w, 30)
	hb.add_child(bar_wrap)

	var track := ColorRect.new()
	track.color = Color(0.84, 0.76, 0.62, 0.95)
	track.position = Vector2(0, 19)
	track.size = Vector2(bar_w, 7)
	bar_wrap.add_child(track)

	var fill := ColorRect.new()
	fill.color = Color(0.92, 0.60, 0.12, 0.98)
	fill.position = Vector2(0, 19)
	fill.size = Vector2(4, 7)
	bar_wrap.add_child(fill)
	_progress_fill = fill

	for mark in [
		{"txt": "Inicio", "x": 0.0, "off": 0.0},
		{"txt": "Río", "x": 0.40, "off": -10.0},
		{"txt": "Cima", "x": 0.52, "off": -14.0},
		{"txt": "Valle", "x": 0.79, "off": -14.0},
		{"txt": "Meta", "x": 1.0, "off": -28.0},
	]:
		var mx := float(mark["x"]) * bar_w
		var tick := ColorRect.new()
		tick.color = Color(0.68, 0.46, 0.14, 0.85)
		tick.position = Vector2(clampf(mx - 1.0, 0.0, bar_w - 2.0), 16)
		tick.size = Vector2(2, 13)
		bar_wrap.add_child(tick)

		var ml := Label.new()
		ml.text = str(mark["txt"])
		ml.position = Vector2(clampf(mx + float(mark["off"]), 0.0, bar_w - 30.0), 0)
		ml.add_theme_font_size_override("font_size", 11)
		ml.add_theme_color_override("font_color", Color(0.28, 0.17, 0.08))
		bar_wrap.add_child(ml)

	var dot := ColorRect.new()
	dot.color = Color(0.10, 0.66, 0.62, 1.0)
	dot.position = Vector2(0, 16)
	dot.size = Vector2(10, 13)
	bar_wrap.add_child(dot)
	_progress_dot = dot

	var flag_lbl := Label.new()
	flag_lbl.text = "🏳"
	flag_lbl.add_theme_font_size_override("font_size", 15)
	flag_lbl.add_theme_color_override("font_color", Color(0.54, 0.44, 0.32))
	hb.add_child(flag_lbl)
	_progress_flag_lbl = flag_lbl

	var combo_lbl := Label.new()
	combo_lbl.text = ""
	combo_lbl.add_theme_font_size_override("font_size", 13)
	combo_lbl.add_theme_color_override("font_color", Color(0.84, 0.44, 0.06))
	hb.add_child(combo_lbl)
	_progress_combo_lbl = combo_lbl

	var best_lbl := Label.new()
	best_lbl.text = ("🏆 %.1fs" % GameState.autumn_race_best_time) if GameState.autumn_race_best_time > 0.0 else "🏆 --"
	best_lbl.add_theme_font_size_override("font_size", 12)
	best_lbl.add_theme_color_override("font_color", Color(0.28, 0.17, 0.08))
	hb.add_child(best_lbl)
	_progress_best_lbl = best_lbl

	add_child(layer)
	_progress_layer = layer


func _update_progress_bar() -> void:
	if not is_instance_valid(_progress_fill) or not is_instance_valid(player):
		return
	var prog := clampf((4.0 - player.global_position.z) / 356.0, 0.0, 1.0)
	_progress_fill.size.x = maxf(4.0, prog * 340.0)
	_progress_dot.position.x = clampf(prog * 330.0, 0.0, 330.0)
	if is_instance_valid(_progress_flag_lbl):
		_progress_flag_lbl.text = "🚩" if _has_golden_flag else "🏳"
		_progress_flag_lbl.add_theme_color_override("font_color", Color(0.86, 0.52, 0.06) if _has_golden_flag else Color(0.54, 0.44, 0.32))
	if is_instance_valid(_progress_combo_lbl):
		_progress_combo_lbl.text = ("×%d" % _coin_combo) if _coin_combo >= 2 else ""


func _on_coin_picked(area: Area3D) -> void:
	area.visible = false
	_coins_found += 1
	_coin_combo = mini(_coin_combo + 1, 5)
	_coin_combo_timer = 4.5
	var pts := 15 * _coin_combo
	GameState.add_rewards(5, 5)
	MissionManager.session_score += pts
	hud.set_score(MissionManager.session_score)
	_play_sfx("collect")


func _spawn_autumn_coins() -> void:
	var coin_spots := [
		Vector3(0.0, 1.0, -1.0), Vector3(2.2, 1.8, -7.2), Vector3(-1.8, 1.0, -11.5),
		Vector3(0.0, 1.5, -18.0), Vector3(0.0, 2.0, -24.5), Vector3(0.0, 2.4, -31.5),
		Vector3(-1.6, 1.6, -42.0), Vector3(1.6, 1.6, -50.0), Vector3(0.0, 1.4, -60.0),
		Vector3(-2.8, 1.1, -78.0), Vector3(2.8, 1.1, -86.0), Vector3(0.0, 1.1, -93.0),
		Vector3(-2.5, 1.1, -101.0), Vector3(2.5, 1.1, -108.0), Vector3(0.0, 1.1, -114.0),
		Vector3(-2.0, 1.1, -121.0), Vector3(2.0, 1.1, -124.0),
	]
	var mat_coin := StandardMaterial3D.new()
	mat_coin.albedo_color = Color(1.0, 0.80, 0.16)
	mat_coin.metallic = 0.85
	mat_coin.roughness = 0.22
	mat_coin.emission_enabled = true
	mat_coin.emission = Color(1.0, 0.68, 0.12)
	mat_coin.emission_energy_multiplier = 0.65

	for pos in coin_spots:
		var area := Area3D.new()
		area.position = pos
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.42
		cm.bottom_radius = 0.42
		cm.height = 0.14
		cm.radial_segments = 12
		cm.material = mat_coin
		mi.mesh = cm
		mi.rotation.x = PI * 0.5
		area.add_child(mi)

		var col := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 0.85
		col.shape = sp
		area.add_child(col)

		area.body_entered.connect(func(body: Node3D) -> void:
			if body == player and area.visible:
				_on_coin_picked(area)
		)
		add_child(area)
		_spinning_coins.append(mi)


func _spawn_mushroom_trampolines() -> void:
	# Setas trampolín gigantes que impulsan hacia arriba al pisarlas
	var spots := [Vector3(2.2, 0.0, -7.2), Vector3(-2.2, 0.0, -15.0)]
	var mat_cap := StandardMaterial3D.new()
	mat_cap.albedo_color = Color(0.92, 0.26, 0.18)
	mat_cap.roughness = 0.45
	var mat_stem := StandardMaterial3D.new()
	mat_stem.albedo_color = Color(0.96, 0.90, 0.78)
	mat_stem.roughness = 0.78

	for pos in spots:
		var mush := Area3D.new()
		mush.position = pos
		var stem := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.34
		sm.bottom_radius = 0.44
		sm.height = 0.65
		sm.material = mat_stem
		stem.mesh = sm
		stem.position.y = 0.32
		mush.add_child(stem)

		var cap := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 0.88
		cm.height = 0.68
		cm.material = mat_cap
		cap.mesh = cm
		cap.position.y = 0.68
		mush.add_child(cap)
		for spot_p in [Vector3(0.0, 1.00, 0.0), Vector3(0.46, 0.84, 0.30), Vector3(-0.44, 0.84, 0.28), Vector3(0.26, 0.84, -0.44), Vector3(-0.34, 0.83, -0.38)]:
			var sp := MeshInstance3D.new()
			var spm := SphereMesh.new()
			spm.radius = 0.12
			spm.height = 0.08
			spm.material = mat_stem
			sp.mesh = spm
			sp.position = spot_p
			mush.add_child(sp)

		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = 0.95
		cs.height = 0.9
		col.shape = cs
		col.position.y = 0.65
		mush.add_child(col)

		mush.body_entered.connect(func(body: Node3D) -> void:
			if body == player:
				player.velocity.y = 7.4
				_play_sfx("jump")
				var tw := create_tween()
				tw.tween_property(cap, "scale", Vector3(1.22, 0.72, 1.22), 0.08)
				tw.tween_property(cap, "scale", Vector3.ONE, 0.18)
		)
		add_child(mush)


func _spawn_falling_leaves() -> void:
	var leaves := CPUParticles3D.new()
	leaves.position = Vector3(0.0, 10.5, -28.0)
	leaves.amount = 36
	leaves.lifetime = 5.5
	leaves.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	leaves.emission_box_extents = Vector3(12.0, 1.0, 38.0)
	leaves.direction = Vector3(0.35, -1.0, 0.15)
	leaves.spread = 28.0
	leaves.initial_velocity_min = 1.4
	leaves.initial_velocity_max = 2.6
	leaves.gravity = Vector3(0.25, -0.8, 0.0)
	var bm := BoxMesh.new()
	bm.size = Vector3(0.24, 0.04, 0.16)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.56, 0.14)
	bm.material = mat
	leaves.mesh = bm
	add_child(leaves)

	# Segundo emisor para el tramo largo, Montaña de Arce y bajada final
	var leaves_far := leaves.duplicate() as CPUParticles3D
	leaves_far.position = Vector3(0.0, 18.0, -162.0)
	leaves_far.amount = 48
	leaves_far.emission_box_extents = Vector3(18.0, 2.0, 92.0)
	add_child(leaves_far)


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _process(delta: float) -> void:
	_course_time += delta
	for c in _spinning_coins:
		if is_instance_valid(c):
			c.rotate_y(delta * 2.6)
	for sb in _spin_bars:
		if is_instance_valid(sb):
			sb.rotate_y(delta * 1.45)
	for sl in _sliding_logs:
		var node := sl["node"] as Node3D
		if is_instance_valid(node):
			node.position.x = sin(_course_time * float(sl["speed"]) + float(sl["phase"])) * 3.1
	for rl in _river_logs:
		var rnode := rl["node"] as Node3D
		if is_instance_valid(rnode):
			rnode.position.x = float(rl["base_x"]) + sin(_course_time * 1.15 + float(rl["phase"])) * 1.4
	for wm_s in _windmill_sails:
		if is_instance_valid(wm_s):
			wm_s.rotate_z(delta * 0.65)
	for l_d in _sky_lanterns:
		var ln := l_d["node"] as Node3D
		if is_instance_valid(ln):
			ln.position.y = float(l_d["base_y"]) + sin(_course_time * 0.8 + float(l_d["phase"])) * 1.2
	for p_d in _pendulum_logs:
		var piv := p_d["node"] as Node3D
		if is_instance_valid(piv):
			piv.rotation.z = sin(_course_time * float(p_d["speed"]) + float(p_d["phase"])) * 0.68
	if _coin_combo_timer > 0.0:
		_coin_combo_timer -= delta
		if _coin_combo_timer <= 0.0:
			_coin_combo = 0
	_update_progress_bar()

	# Ráfagas suaves de viento lateral en la parte media/alta de la Montaña de Arce
	if _race_started and not _race_finished and is_instance_valid(player) and player.can_move and player.global_position.y > 4.0 and player.global_position.z < -160.0 and player.global_position.z > -195.0:
		player.global_position.x += sin(_course_time * 0.9) * 1.2 * delta

	# Detección exacta al llegar al CENTRO de la cima (solo ahí se agarra la bandera!)
	if _race_started and not _race_finished and not _has_golden_flag and is_instance_valid(player):
		var dist_summit := Vector2(player.global_position.x, player.global_position.z - (-177.0)).length()
		if player.global_position.y >= 12.6 and dist_summit <= 2.6:
			_collect_summit_flag()
		# Advertencia grande + 1.0 s de margen si intenta bajar sin Bandera
		elif player.global_position.y >= 11.5 and player.global_position.z < -181.5:
			_ensure_flag_warning_ui()
			if not _flag_warn_active:
				_flag_warn_active = true
				_flag_warn_timer = 0.0
				_play_sfx("alert")
			_flag_warn_timer += delta
			_flag_warn_layer.visible = true
			var rem := maxf(1.0 - _flag_warn_timer, 0.0)
			if is_instance_valid(_flag_warn_sub):
				_flag_warn_sub.text = "Toma la Bandera Dorada en el centro · %.1f s" % rem
			if _flag_warn_timer >= 1.0:
				_flag_warn_timer = 0.0
				_flag_warn_active = false
				_flag_warn_layer.visible = false
				_flash_gold_return()
				player.global_position = Vector3(0.0, 15.2, -172.0)
				player.velocity = Vector3.ZERO
		elif _flag_warn_active:
			_flag_warn_active = false
			_flag_warn_timer = 0.0
			if is_instance_valid(_flag_warn_layer):
				_flag_warn_layer.visible = false

	# El Guardián del Ojo vigila al jugador y activa la anomalía al acercarse a la Meta
	if is_instance_valid(_eye_guardian) and is_instance_valid(player):
		_eye_guardian.position.y = 6.2 + sin(_course_time * 1.8) * 0.65
		_eye_guardian.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)
		for ri in _eye_rings.size():
			_eye_rings[ri].rotate_z(delta * (1.8 if ri == 0 else -1.5))
		if not _anomaly_triggered and player.global_position.z < -226.0:
			_anomaly_triggered = true
			_play_sfx("alert")
			hud.set_objective("👁 ¡EL OJO DESPERTÓ! ¡Impulso lunar hacia la Meta!")
			if is_instance_valid(_player_lantern):
				_player_lantern.light_color = Color(0.45, 0.98, 0.84)
			player.velocity.y = maxf(player.velocity.y, 7.5)

	# Animalitos perseguidores rápidos tras agarrar la Bandera Dorada (con 2s de ventaja inicial)
	if _escape_active and not _race_finished and is_instance_valid(player):
		if _escape_grace_timer > 0.0:
			_escape_grace_timer -= delta
			return
		for i in _chasers.size():
			var ch := _chasers[i]
			if not is_instance_valid(ch):
				continue
			var target := player.global_position
			var dir := target - ch.global_position
			var dist := dir.length()
			if dist < 1.32:
				if player.has_method("play_void_fall_anim"):
					player.play_void_fall_anim()
				_finish_race(false, "¡Te atraparon los lobos de sombra!")
				return
			var speed := 4.8 + float(i) * 0.35
			ch.global_position += dir.normalized() * speed * delta
			ch.position.y += sin(_course_time * 10.0 + float(i)) * 0.03
			ch.look_at(Vector3(target.x, ch.global_position.y, target.z), Vector3.UP)

	if _race_finished:
		return

	if not _race_started:
		_countdown -= delta
		if _countdown > 0.0:
			countdown_label.text = str(int(ceil(_countdown)))
		else:
			_race_started = true
			countdown_label.text = "¡YA!"
			player.can_move = true
			hud.timer_running = true
			hud.set_objective("Carrera de Otoño · ¡Llega a la Meta!")
			get_tree().create_timer(0.8).timeout.connect(func() -> void:
				if is_instance_valid(countdown_label):
					countdown_label.visible = false
			)
		return

	_time_left -= delta
	if _time_left <= 0.0:
		_finish_race(false, "¡Se acabó el tiempo!")
	elif _escape_active:
		hud.set_objective("⚠ ¡ESCAPE NOCTURNO! Corre a la Meta · ⏱ %ds" % ceili(_time_left))
	else:
		var mode_txt := " · Podio activo" if _is_multiplayer else ""
		hud.set_objective("Carrera de Otoño · ⏱ %ds · Monedas: %d%s" % [ceili(_time_left), _coins_found, mode_txt])


func _on_checkpoint_body_entered(body: Node3D, checkpoint_path: NodePath) -> void:
	if body == player and not _race_finished:
		var checkpoint_marker := get_node_or_null(checkpoint_path) as Marker3D
		if checkpoint_marker:
			_current_checkpoint = checkpoint_marker.global_position
			_play_sfx("collect")
			hud.set_objective("★ ¡Checkpoint otoñal guardado!")


func _apply_pendulum_push(pivot: Node3D, speed: float, phase: float) -> void:
	_play_sfx("alert")
	var swing_vel := cos(_course_time * speed + phase)
	var dir_x := 1.0 if swing_vel >= 0.0 else -1.0
	if is_instance_valid(pivot):
		var dx := player.global_position.x - pivot.global_position.x
		if absf(swing_vel) < 0.15 and absf(dx) > 0.05:
			dir_x = 1.0 if dx > 0.0 else -1.0
	if player.has_method("apply_knockback"):
		player.apply_knockback(Vector3(dir_x * 13.0, 0.0, 1.2), 0.30)
	else:
		player.velocity = Vector3(dir_x * 13.0, 0.0, 1.2)


func _respawn_at_checkpoint() -> void:
	_coin_combo = 0
	_coin_combo_timer = 0.0
	_play_sfx("alert")
	player.global_position = _current_checkpoint
	player.velocity = Vector3.ZERO
	# Si el Escape Nocturno está activo, los lobos vuelven a aparecer detrás del último checkpoint
	if _escape_active and _chasers.size() > 0:
		_escape_grace_timer = 1.6
		var offsets := [
			Vector3(-2.4, 0.2, 5.5),
			Vector3(2.4, 0.2, 5.5),
			Vector3(0.0, 0.2, 7.0),
		]
		for i in _chasers.size():
			var ch := _chasers[i]
			if is_instance_valid(ch):
				ch.global_position = _current_checkpoint + offsets[i % offsets.size()]


func _on_hazard_body_entered(body: Node3D) -> void:
	if body == player and not _race_finished:
		_respawn_at_checkpoint()


func _on_finish_zone_body_entered(body: Node3D) -> void:
	if body != player or _race_finished:
		return
	if not _has_golden_flag:
		_play_sfx("alert")
		hud.set_objective("🔒 ¡Necesitas la Bandera Dorada de la cima para ganar!")
		player.global_position = Vector3(0.0, 15.2, -172.0)
		player.velocity = Vector3.ZERO
		return
	if _is_multiplayer:
		var nm := get_node_or_null("/root/NakamaManager")
		if nm and nm.has_method("send_expedition_event"):
			nm.send_expedition_event("race_finish", "%s|%.2f" % [GameState.player_name, hud.elapsed_seconds])
	_finish_race(true, "")


func _on_net_event(ev: Dictionary) -> void:
	if not _is_multiplayer:
		return
	var ev_type := str(ev.get("event", ""))
	var payload := str(ev.get("id", "Rival"))
	if ev_type == "race_summit" and _summit_claimed_by.is_empty():
		_summit_claimed_by = payload
		hud.set_objective("🚩 ¡%s llegó primero a la Cima!" % payload)
	elif ev_type == "race_finish":
		var parts := payload.split("|")
		var rname: String = parts[0] if parts.size() > 0 else "Rival"
		var rtime: float = float(parts[1]) if parts.size() > 1 else hud.elapsed_seconds
		_podium_results.append({"name": rname, "time": rtime})
		_podium_results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["time"]) < float(b["time"]))
		if not _race_finished and _first_winner_name.is_empty():
			_first_winner_name = rname
			_finish_race(false, "¡%s cruzó primero la Meta!" % _first_winner_name)


func _finish_race(won: bool, reason: String) -> void:
	_race_finished = true
	player.can_move = false
	hud.timer_running = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var title_lbl := result_panel.get_node_or_null("Layout/TitleLabel") as Label
	var final_time: float = hud.elapsed_seconds
	if won:
		if title_lbl:
			title_lbl.text = "¡META ALCANZADA!"
			title_lbl.add_theme_color_override("font_color", Color(0.0, 0.92, 1.0))
		_play_sfx("victory")
		if player.has_method("play_celebrate"):
			player.play_celebrate()
		var flag_mult := 2 if _has_golden_flag else 1
		var reward: int = GameState.SCORE_REWARDS["minigame_win"] * flag_mult
		MissionManager.session_score += reward
		hud.set_score(MissionManager.session_score)
		hud.set_objective("¡Gran Expedición de Otoño completada!")
		GameState.total_score += reward
		GameState.matches_played += 1
		GameState.wins += 1
		GameState.add_rewards(80 * flag_mult, 40 * flag_mult)
		GameState.record_match("CARRERA DE OTOÑO", true, reward)
		var is_new_record := false
		if GameState.autumn_race_best_time <= 0.0 or final_time < GameState.autumn_race_best_time:
			GameState.autumn_race_best_time = final_time
			GameState.save_data()
			is_new_record = true
		_best_time = GameState.autumn_race_best_time
		_podium_results.append({"name": GameState.player_name, "time": final_time})
		_podium_results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["time"]) < float(b["time"]))
		var rec_txt := "🏆 ¡NUEVO RÉCORD PERSONAL!\n" if is_new_record else ("Mejor tiempo: %.2f s\n" % _best_time)
		var place_txt := "1.º LUGAR · " if _is_multiplayer else ""
		var flag_txt := "🚩 Bonus Bandera ×2\n" if _has_golden_flag else ""
		var podium_txt := ""
		if _is_multiplayer and _podium_results.size() > 0:
			podium_txt = "\nPodio:"
			for pi in mini(_podium_results.size(), 3):
				podium_txt += "\n%d.º %s — %.2f s" % [pi + 1, str(_podium_results[pi]["name"]), float(_podium_results[pi]["time"])]
		result_details.text = "%s%s%sTiempo: %.2f s\nMonedas recogidas: %d\nRecompensa: +%d puntos%s" % [
			rec_txt, place_txt, flag_txt, final_time, _coins_found, reward, podium_txt
		]
	else:
		if title_lbl:
			title_lbl.text = "¡TE ATRAPARON!" if "lobos" in reason.to_lower() else "¡FIN DE LA CARRERA!"
			title_lbl.add_theme_color_override("font_color", Color(1.0, 0.30, 0.28))
		_play_sfx("alert")
		GameState.matches_played += 1
		GameState.record_match("CARRERA DE OTOÑO", false, _coins_found * 15)
		hud.set_objective(reason)
		result_details.text = "%s\nTiempo: %.2f s · Monedas: %d" % [reason, final_time, _coins_found]

	result_panel.visible = true


func _on_retry_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_arena_button_pressed() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
