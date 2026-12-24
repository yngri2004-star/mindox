extends Node3D
## Camino del Bosque Mágico (reemplaza Caza de Cristales):
## Tablero 3D colorido de 36 casillas en curva S con dado animado, atajos,
## castigos divertidos, monedas y carrera contra Zorro Rival o jugadores Nakama.

const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"
const TOTAL_TILES := 36

const SPECIAL_TILES := {
	4:  {"type": "coins", "label": "+30", "color": Color(0.98, 0.78, 0.16), "msg": "🪙 ¡TESORO! +30 monedas, 1 Poder y tiras otra vez"},
	6:  {"type": "bridge","to": 13, "label": "⇄13", "color": Color(0.14, 0.78, 0.62), "msg": "🌉 ¡PUENTE SECRETO! Cruzas directo a la casilla 13"},
	7:  {"type": "boost", "val": 3, "label": "+3", "color": Color(0.20, 0.78, 0.36), "msg": "⚡ ¡ATAJO! Avanzas +3 casillas"},
	11: {"type": "back",  "val": 3, "label": "-3", "color": Color(0.90, 0.24, 0.22), "msg": "⚠ ¡TRAMPA DE TRONCOS! Retrocedes -3"},
	14: {"type": "skip",  "label": "✕",  "color": Color(0.60, 0.30, 0.84), "msg": "🌀 ¡MAREO MÁGICO! Pierdes 1 turno"},
	17: {"type": "boost", "val": 4, "label": "+4", "color": Color(0.14, 0.76, 0.86), "msg": "🌊 ¡SALTO DEL LAGO! Avanzas +4 casillas"},
	19: {"type": "swap",  "label": "⇄",  "color": Color(0.94, 0.36, 0.72), "msg": "⇄ ¡INTERCAMBIO MÁGICO! Cambias de casilla"},
	22: {"type": "back",  "val": 3, "label": "-3", "color": Color(0.90, 0.24, 0.22), "msg": "🍄 ¡SETA TRAVIESA! Retrocedes -3"},
	24: {"type": "coins", "label": "+30", "color": Color(0.98, 0.78, 0.16), "msg": "🪙 ¡COFRE! +30 monedas, 1 Poder y tiras otra vez"},
	28: {"type": "skip",  "label": "✕",  "color": Color(0.60, 0.30, 0.84), "msg": "🕸 ¡TELARAÑA! Pierdes 1 turno"},
	31: {"type": "boost", "val": 3, "label": "+3", "color": Color(0.20, 0.78, 0.36), "msg": "🚀 ¡VIENTO FAVORABLE! Avanzas +3 casillas"},
	33: {"type": "back",  "val": 3, "label": "-3", "color": Color(0.90, 0.24, 0.22), "msg": "⚠ ¡ÚLTIMA TRAMPA! Retrocedes -3"},
}

@onready var hud: CanvasLayer = $GameHud
@onready var board_root: Node3D = $BoardRoot
@onready var player: CharacterBody3D = $Player

var _tile_positions: Array[Vector3] = []
var _player_tile: int = 0
var _rival_tile: int = 0
var _player_skip: bool = false
var _rival_skip: bool = false
var _shields: int = 1
var _double_dice: int = 1
var _use_double_next: bool = false
var _shield_btn: Button = null
var _double_btn: Button = null
var _busy: bool = false
var _game_over: bool = false
var _is_multiplayer: bool = false
var _rival_token: Node3D = null
var _board_cam: Camera3D = null
var _die_mesh: MeshInstance3D = null
var _spinning_props: Array[Node3D] = []
var _remote_tiles: Dictionary = {}

var _ui_layer: CanvasLayer = null
var _roll_btn: Button = null
var _status_lbl: Label = null
var _event_card: PanelContainer = null
var _event_lbl: Label = null
var _result_card: PanelContainer = null
var _result_title: Label = null
var _result_details: Label = null
var _time_accum: float = 0.0


func _ready() -> void:
	CelestialArenaBackdrop.attach_to(self)
	var nm := get_node_or_null("/root/NakamaManager")
	_is_multiplayer = (nm != null and not nm.current_match_id.is_empty() and nm.players_in_match.size() > 1)
	if nm and nm.has_signal("expedition_event_received"):
		if not nm.expedition_event_received.is_connected(_on_net_event):
			nm.expedition_event_received.connect(_on_net_event)

	if is_instance_valid(player):
		player.can_move = false
		player.set_physics_process(false)

	_build_board_world()
	_build_rival_token()
	_build_board_camera()
	_build_3d_die()
	_build_board_ui()

	if is_instance_valid(player):
		player.global_position = _tile_positions[0] + Vector3(-0.7, 0.45, 0.0)
	if is_instance_valid(_rival_token):
		_rival_token.global_position = _tile_positions[0] + Vector3(0.7, 0.45, 0.0)

	hud.set_objective("Camino del Bosque · ¡Llega primero a la casilla 36!")
	_update_status_text()


func _build_board_world() -> void:
	# Gran pradera verde vibrante
	var mat_grass := StandardMaterial3D.new()
	mat_grass.albedo_color = Color(0.38, 0.76, 0.24)
	mat_grass.roughness = 0.88
	var mat_dirt := StandardMaterial3D.new()
	mat_dirt.albedo_color = Color(0.46, 0.30, 0.16)
	mat_dirt.roughness = 0.92
	var mat_brown := StandardMaterial3D.new()
	mat_brown.albedo_color = Color(0.62, 0.36, 0.14)
	mat_brown.roughness = 0.78
	var mat_white := StandardMaterial3D.new()
	mat_white.albedo_color = Color(0.98, 0.96, 0.90)
	mat_white.roughness = 0.74
	var mat_rim := StandardMaterial3D.new()
	mat_rim.albedo_color = Color(0.36, 0.20, 0.08)
	mat_rim.roughness = 0.85
	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.40, 0.23, 0.11)
	mat_wood.roughness = 0.84
	var mat_leaf_g := StandardMaterial3D.new()
	mat_leaf_g.albedo_color = Color(0.22, 0.62, 0.18)
	mat_leaf_g.roughness = 0.80
	var mat_leaf_l := StandardMaterial3D.new()
	mat_leaf_l.albedo_color = Color(0.34, 0.74, 0.22)
	mat_leaf_l.roughness = 0.80
	var mat_apple := StandardMaterial3D.new()
	mat_apple.albedo_color = Color(0.92, 0.16, 0.14)
	mat_apple.roughness = 0.35
	var mat_water := StandardMaterial3D.new()
	mat_water.albedo_color = Color(0.20, 0.72, 0.96)
	mat_water.roughness = 0.18
	mat_water.emission_enabled = true
	mat_water.emission = Color(0.10, 0.45, 0.70)
	mat_water.emission_energy_multiplier = 0.25
	var mat_sand := StandardMaterial3D.new()
	mat_sand.albedo_color = Color(0.88, 0.76, 0.50)
	mat_sand.roughness = 0.90
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(1.0, 0.80, 0.18)
	mat_gold.metallic = 0.78
	mat_gold.roughness = 0.22
	var mat_cap := StandardMaterial3D.new()
	mat_cap.albedo_color = Color(0.92, 0.22, 0.18)
	mat_cap.roughness = 0.45
	var mat_stem := StandardMaterial3D.new()
	mat_stem.albedo_color = Color(0.96, 0.92, 0.82)

	var meadow := StaticBody3D.new()
	var m_mi := MeshInstance3D.new()
	var m_bm := BoxMesh.new()
	m_bm.size = Vector3(68.0, 2.0, 48.0)
	m_bm.material = mat_grass
	m_mi.mesh = m_bm
	m_mi.position.y = -1.0
	meadow.add_child(m_mi)
	var m_col := CollisionShape3D.new()
	var m_cs := BoxShape3D.new()
	m_cs.size = Vector3(68.0, 2.0, 48.0)
	m_col.shape = m_cs
	m_col.position.y = -1.0
	meadow.add_child(m_col)
	board_root.add_child(meadow)

	# 2 Estanques azules cristalinos (como en la imagen de referencia)
	for pcfg in [
		{"pos": Vector3(13.5, 0.05, -13.5), "sx": 9.5, "sz": 5.8},
		{"pos": Vector3(-16.5, 0.05, 11.5), "sx": 8.5, "sz": 5.6},
	]:
		var rim := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 1.0
		rm.bottom_radius = 1.05
		rm.height = 0.14
		rm.radial_segments = 24
		rm.material = mat_sand
		rim.mesh = rm
		rim.position = pcfg["pos"]
		rim.scale = Vector3(float(pcfg["sx"]) * 1.12, 1.0, float(pcfg["sz"]) * 1.12)
		board_root.add_child(rim)

		var pond := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 1.0
		pm.bottom_radius = 1.0
		pm.height = 0.18
		pm.radial_segments = 24
		pm.material = mat_water
		pond.mesh = pm
		pond.position = pcfg["pos"] + Vector3(0.0, 0.03, 0.0)
		pond.scale = Vector3(float(pcfg["sx"]), 1.0, float(pcfg["sz"]))
		board_root.add_child(pond)

	# --- 36 CASILLAS EN CURVA "S" (0 = START, 1..36 = CAMINO NUMERADO) ---
	_tile_positions.clear()
	_tile_positions.append(Vector3(-22.5, 0.25, -13.5)) # Casilla 0 (START)
	# Serpiente suave inspirada en la referencia (4 columnas en S)
	var pts := [
		Vector3(-21.0, 0.25, -10.5), Vector3(-20.2, 0.25, -6.5),  Vector3(-20.8, 0.25, -2.5),  # 1-3
		Vector3(-21.0, 0.25,  1.5),  Vector3(-19.5, 0.25,  5.2),  Vector3(-16.0, 0.25,  6.2),  # 4-6
		Vector3(-12.5, 0.25,  4.8),  Vector3(-11.2, 0.25,  1.0),  Vector3(-11.5, 0.25, -3.0),  # 7-9
		Vector3(-11.8, 0.25, -7.0),  Vector3(-11.5, 0.25, -11.0), Vector3(-9.2, 0.25, -14.2),  # 10-12
		Vector3(-5.2, 0.25, -15.0),  Vector3(-1.5, 0.25, -13.6),  Vector3(-0.4, 0.25, -9.8),   # 13-15
		Vector3(-0.8, 0.25, -5.8),   Vector3(-1.8, 0.25, -1.8),   Vector3(-2.6, 0.25,  2.2),   # 16-18
		Vector3(-3.0, 0.25,  6.2),   Vector3(-2.8, 0.25, 10.2),   Vector3(-0.6, 0.25, 13.6),   # 19-21
		Vector3( 3.4, 0.25, 14.6),   Vector3( 7.2, 0.25, 13.2),   Vector3( 8.6, 0.25,  9.4),   # 22-24
		Vector3( 8.4, 0.25,  5.4),   Vector3( 7.6, 0.25,  1.4),   Vector3( 7.2, 0.25, -2.6),   # 25-27
		Vector3( 7.8, 0.25, -6.6),   Vector3(10.8, 0.25, -8.8),   Vector3(14.8, 0.25, -8.0),   # 28-30
		Vector3(17.4, 0.25, -4.8),   Vector3(18.0, 0.25, -0.8),   Vector3(17.8, 0.25,  3.2),   # 31-33
		Vector3(17.6, 0.25,  7.2),   Vector3(18.2, 0.25, 11.2),   Vector3(20.5, 0.25, 14.6),   # 34-36 (FINISH)
	]
	for p in pts:
		_tile_positions.append(p)

	for i in range(1, _tile_positions.size()):
		var pos: Vector3 = _tile_positions[i]
		var is_special: bool = SPECIAL_TILES.has(i)
		var tile := MeshInstance3D.new()
		var tcm := CylinderMesh.new()
		tcm.top_radius = 1.95 if i == TOTAL_TILES else 1.65
		tcm.bottom_radius = tcm.top_radius + 0.14
		tcm.height = 0.44
		tcm.radial_segments = 18
		if i == TOTAL_TILES:
			tcm.material = mat_gold
		elif is_special:
			var smat := StandardMaterial3D.new()
			smat.albedo_color = SPECIAL_TILES[i]["color"]
			smat.roughness = 0.45
			smat.emission_enabled = true
			smat.emission = SPECIAL_TILES[i]["color"]
			smat.emission_energy_multiplier = 0.35
			tcm.material = smat
		else:
			tcm.material = mat_brown if i % 2 == 0 else mat_white
		tile.mesh = tcm
		tile.position = pos
		board_root.add_child(tile)

		# Aro borde oscuro para lectura nítida
		var trim := MeshInstance3D.new()
		var trm := TorusMesh.new()
		trm.inner_radius = tcm.top_radius - 0.08
		trm.outer_radius = tcm.top_radius + 0.10
		trm.material = mat_rim
		trim.mesh = trm
		trim.position = pos + Vector3(0.0, 0.16, 0.0)
		board_root.add_child(trim)

		# Número mucho más grande y legible sobre la casilla
		var lbl := Label3D.new()
		lbl.text = "META" if i == TOTAL_TILES else (str(i) + ("\n" + str(SPECIAL_TILES[i]["label"]) if is_special else ""))
		lbl.position = pos + Vector3(0.0, 0.30, 0.0)
		lbl.rotation.x = -PI * 0.5
		lbl.font_size = 76 if not is_special else 56
		lbl.modulate = Color(0.18, 0.10, 0.04) if (i % 2 == 1 and not is_special and i != TOTAL_TILES) else Color(1.0, 0.98, 0.92)
		lbl.outline_size = 12
		lbl.outline_modulate = Color(0.10, 0.06, 0.04)
		board_root.add_child(lbl)

		# Íconos 3D flotantes en todas las casillas especiales
		if is_special:
			var stype_i := str(SPECIAL_TILES[i]["type"])
			if stype_i == "coins":
				var coin := MeshInstance3D.new()
				var c_cm := CylinderMesh.new()
				c_cm.top_radius = 0.48
				c_cm.bottom_radius = 0.48
				c_cm.height = 0.14
				c_cm.material = mat_gold
				coin.mesh = c_cm
				coin.rotation.x = PI * 0.5
				coin.position = pos + Vector3(0.0, 1.55, 0.0)
				board_root.add_child(coin)
				_spinning_props.append(coin)
			elif stype_i == "boost" or stype_i == "bridge":
				var gem := MeshInstance3D.new()
				var gm := CylinderMesh.new()
				gm.top_radius = 0.0
				gm.bottom_radius = 0.42
				gm.height = 0.95
				var gmat := StandardMaterial3D.new()
				gmat.albedo_color = SPECIAL_TILES[i]["color"]
				gmat.emission_enabled = true
				gmat.emission = SPECIAL_TILES[i]["color"]
				gmat.emission_energy_multiplier = 1.2
				gm.material = gmat
				gem.mesh = gm
				gem.position = pos + Vector3(0.0, 1.65, 0.0)
				board_root.add_child(gem)
				_spinning_props.append(gem)
			elif stype_i == "back":
				var spike := MeshInstance3D.new()
				var skm := CylinderMesh.new()
				skm.top_radius = 0.42
				skm.bottom_radius = 0.0
				skm.height = 0.85
				var skmat := StandardMaterial3D.new()
				skmat.albedo_color = Color(0.96, 0.24, 0.20)
				skmat.emission_enabled = true
				skmat.emission = Color(0.96, 0.20, 0.16)
				skmat.emission_energy_multiplier = 0.8
				skm.material = skmat
				spike.mesh = skm
				spike.position = pos + Vector3(0.0, 1.45, 0.0)
				board_root.add_child(spike)
				_spinning_props.append(spike)
			elif stype_i == "skip" or stype_i == "swap":
				var ring := MeshInstance3D.new()
				var rtm := TorusMesh.new()
				rtm.inner_radius = 0.36
				rtm.outer_radius = 0.50
				var rmat := StandardMaterial3D.new()
				rmat.albedo_color = SPECIAL_TILES[i]["color"]
				rmat.emission_enabled = true
				rmat.emission = SPECIAL_TILES[i]["color"]
				rmat.emission_energy_multiplier = 1.2
				rtm.material = rmat
				ring.mesh = rtm
				ring.position = pos + Vector3(0.0, 1.50, 0.0)
				board_root.add_child(ring)
				_spinning_props.append(ring)

	# Letreros START y FINISH de madera
	_spawn_signpost(Vector3(-23.0, 0.0, -15.8), "START", mat_wood)
	_spawn_signpost(Vector3(24.0, 0.0, 14.5), "FINISH", mat_wood)

	# Árbol de manzanas junto a la meta (como la referencia!)
	_spawn_tree(Vector3(26.2, 0.0, 8.2), 1.35, mat_wood, mat_leaf_g, mat_leaf_l, mat_apple, true)

	# Árboles del bosque alrededor de la pradera
	for tpos in [
		Vector3(-26.5, 0.0, -9.0), Vector3(-26.0, 0.0, 2.0), Vector3(-16.0, 0.0, -2.5),
		Vector3(-6.5, 0.0, -8.0),  Vector3(3.0, 0.0, -4.0),  Vector3(12.8, 0.0, -1.0),
		Vector3(26.0, 0.0, -10.0), Vector3(26.5, 0.0, -1.5), Vector3(-25.0, 0.0, 18.0),
		Vector3(12.0, 0.0, 19.0),  Vector3(-4.0, 0.0, -19.5), Vector3(14.0, 0.0, -19.5),
	]:
		_spawn_tree(tpos, 0.95, mat_wood, mat_leaf_g, mat_leaf_l, mat_apple, false)

	# Tocones de madera y setas rojas con lunares decorando el prado
	for sp in [Vector3(-24.0, 0.0, -2.5), Vector3(-6.5, 0.0, -10.8), Vector3(3.0, 0.0, 6.8), Vector3(24.0, 0.0, -4.5)]:
		var stump := MeshInstance3D.new()
		var stm := CylinderMesh.new()
		stm.top_radius = 0.95
		stm.bottom_radius = 1.25
		stm.height = 1.15
		stm.material = mat_wood
		stump.mesh = stm
		stump.position = sp + Vector3(0.0, 0.56, 0.0)
		board_root.add_child(stump)
		var top_st := MeshInstance3D.new()
		var tstm := CylinderMesh.new()
		tstm.top_radius = 0.86
		tstm.bottom_radius = 0.86
		tstm.height = 0.08
		tstm.material = mat_sand
		top_st.mesh = tstm
		top_st.position = sp + Vector3(0.0, 1.16, 0.0)
		board_root.add_child(top_st)

	for mp in [Vector3(-15.5, 0.0, 1.8), Vector3(4.2, 0.0, 9.6), Vector3(22.5, 0.0, 11.2), Vector3(-18.5, 0.0, -15.5)]:
		var st := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.22
		sm.bottom_radius = 0.30
		sm.height = 0.50
		sm.material = mat_stem
		st.mesh = sm
		st.position = mp + Vector3(0.0, 0.25, 0.0)
		board_root.add_child(st)
		var cap := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 0.56
		cm.height = 0.44
		cm.material = mat_cap
		cap.mesh = cm
		cap.position = mp + Vector3(0.0, 0.52, 0.0)
		board_root.add_child(cap)

	# Puente atajo visible en 3D conectando casilla 6 → 13 sobre el bosque!
	_build_shortcut_bridge(_tile_positions[6], _tile_positions[13], mat_wood, mat_gold)

	# Flores coloridas, nenúfares en estanques y vallas bajas de madera
	_build_meadow_details(mat_wood, mat_leaf_g)


func _build_shortcut_bridge(from_p: Vector3, to_p: Vector3, mat_wood: StandardMaterial3D, mat_gold: StandardMaterial3D) -> void:
	var mid := (from_p + to_p) * 0.5
	var dir := to_p - from_p
	var length := Vector2(dir.x, dir.z).length()
	var br := Node3D.new()
	br.position = mid + Vector3(0.0, 0.95, 0.0)
	br.rotation.y = atan2(dir.x, dir.z)
	var deck := MeshInstance3D.new()
	var dbm := BoxMesh.new()
	dbm.size = Vector3(1.8, 0.24, length)
	dbm.material = mat_wood
	deck.mesh = dbm
	br.add_child(deck)
	for sx in [-0.88, 0.88]:
		var rail := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(0.16, 0.16, length)
		rbm.material = mat_gold
		rail.mesh = rbm
		rail.position = Vector3(sx, 0.55, 0.0)
		br.add_child(rail)
	var lbl := Label3D.new()
	lbl.text = "🌉 ATAJO 6 → 13"
	lbl.position = Vector3(0.0, 1.55, 0.0)
	lbl.font_size = 42
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.modulate = Color(0.86, 1.0, 0.92)
	lbl.outline_size = 10
	br.add_child(lbl)
	board_root.add_child(br)


func _build_meadow_details(mat_wood: StandardMaterial3D, mat_leaf: StandardMaterial3D) -> void:
	# Nenúfares sobre ambos estanques azules
	for lp in [
		Vector3(10.5, 0.18, -12.5), Vector3(15.5, 0.18, -14.8), Vector3(13.2, 0.18, -11.8),
		Vector3(-14.5, 0.18, 10.5), Vector3(-18.2, 0.18, 12.6), Vector3(-16.0, 0.18, 13.8),
	]:
		var pad := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.top_radius = 0.72
		pcm.bottom_radius = 0.72
		pcm.height = 0.06
		pcm.radial_segments = 12
		pcm.material = mat_leaf
		pad.mesh = pcm
		pad.position = lp
		board_root.add_child(pad)

	# Flores alegres repartidas por la pradera
	var f_cols := [Color(1.0, 0.36, 0.52), Color(1.0, 0.86, 0.18), Color(0.98, 0.98, 1.0), Color(0.68, 0.42, 0.98)]
	var f_mats: Array[StandardMaterial3D] = []
	for c in f_cols:
		var fm := StandardMaterial3D.new()
		fm.albedo_color = c
		f_mats.append(fm)
	for i in range(22):
		var fx := sin(float(i) * 2.3) * 27.0
		var fz := cos(float(i) * 1.7) * 18.0
		var fl := MeshInstance3D.new()
		var fsm := SphereMesh.new()
		fsm.radius = 0.28
		fsm.height = 0.36
		fsm.material = f_mats[i % f_mats.size()]
		fl.mesh = fsm
		fl.position = Vector3(fx, 0.20, fz)
		board_root.add_child(fl)

	# Vallas bajas de madera en el borde trasero y delantero del prado
	for fz in [-22.6, 22.6]:
		var rail := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(62.0, 0.22, 0.22)
		rbm.material = mat_wood
		rail.mesh = rbm
		rail.position = Vector3(0.0, 0.85, fz)
		board_root.add_child(rail)
		for px_i in range(9):
			var post := MeshInstance3D.new()
			var pcm := BoxMesh.new()
			pcm.size = Vector3(0.32, 1.3, 0.32)
			pcm.material = mat_wood
			post.mesh = pcm
			post.position = Vector3(-28.0 + float(px_i) * 7.0, 0.65, fz)
			board_root.add_child(post)


func _spawn_signpost(pos: Vector3, text_val: String, mat_wood: StandardMaterial3D) -> void:
	var post := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.18
	pm.bottom_radius = 0.24
	pm.height = 2.8
	pm.material = mat_wood
	post.mesh = pm
	post.position = pos + Vector3(0.0, 1.4, 0.0)
	board_root.add_child(post)

	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(3.4, 1.05, 0.22)
	bm.material = mat_wood
	board.mesh = bm
	board.position = pos + Vector3(0.0, 2.55, 0.0)
	board_root.add_child(board)

	var lbl := Label3D.new()
	lbl.text = text_val
	lbl.position = pos + Vector3(0.0, 3.25, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 68
	lbl.modulate = Color(1.0, 0.96, 0.86)
	lbl.outline_size = 14
	board_root.add_child(lbl)


func _spawn_tree(pos: Vector3, sc: float, mat_wood: StandardMaterial3D, mat_leaf_a: StandardMaterial3D, mat_leaf_b: StandardMaterial3D, mat_apple: StandardMaterial3D, with_apples: bool) -> void:
	var tr := MeshInstance3D.new()
	var trm := CylinderMesh.new()
	trm.top_radius = 0.36 * sc
	trm.bottom_radius = 0.62 * sc
	trm.height = 3.8 * sc
	trm.material = mat_wood
	tr.mesh = trm
	tr.position = pos + Vector3(0.0, 1.9 * sc, 0.0)
	board_root.add_child(tr)

	for cfg in [
		{"off": Vector3(0.0, 4.3, 0.0), "r": 2.0, "m": mat_leaf_a},
		{"off": Vector3(1.15, 3.6, 0.6), "r": 1.35, "m": mat_leaf_b},
		{"off": Vector3(-1.1, 3.7, -0.5), "r": 1.35, "m": mat_leaf_b},
	]:
		var cr := MeshInstance3D.new()
		var crm := SphereMesh.new()
		crm.radius = float(cfg["r"]) * sc
		crm.height = crm.radius * 1.55
		crm.radial_segments = 10
		crm.rings = 6
		crm.material = cfg["m"]
		cr.mesh = crm
		cr.position = pos + (cfg["off"] as Vector3) * sc
		board_root.add_child(cr)

	if with_apples:
		for ap in [
			Vector3(-1.2, 4.2, 1.5), Vector3(0.6, 4.7, 1.7), Vector3(1.4, 3.8, 1.1),
			Vector3(-0.4, 3.6, 1.8), Vector3(0.9, 4.1, -1.3),
		]:
			var a := MeshInstance3D.new()
			var am := SphereMesh.new()
			am.radius = 0.32 * sc
			am.height = 0.64 * sc
			am.material = mat_apple
			a.mesh = am
			a.position = pos + ap * sc
			board_root.add_child(a)


func _build_rival_token() -> void:
	if _is_multiplayer:
		return
	var fox_sc := load("res://assets/characters/animals/fox_adventurer.glb") as PackedScene
	var tok := Node3D.new()
	tok.name = "ZorroRival"
	if fox_sc:
		var inst := fox_sc.instantiate() as Node3D
		inst.scale = Vector3.ONE * 1.05
		tok.add_child(inst)
	else:
		var bm := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.6
		sm.height = 1.4
		var fm := StandardMaterial3D.new()
		fm.albedo_color = Color(0.96, 0.44, 0.14)
		sm.material = fm
		bm.mesh = sm
		tok.add_child(bm)
	var tag := Label3D.new()
	tag.text = "Zorro Rival"
	tag.position = Vector3(0.0, 2.4, 0.0)
	tag.font_size = 38
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate = Color(1.0, 0.88, 0.48)
	tag.outline_size = 10
	tok.add_child(tag)
	add_child(tok)
	_rival_token = tok


func _build_board_camera() -> void:
	var cam := Camera3D.new()
	cam.name = "BoardCamera"
	cam.fov = 48.0
	cam.position = Vector3(0.0, 32.0, 34.0)
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.0, 1.0), Vector3.UP)
	cam.current = true
	_board_cam = cam


func _build_3d_die() -> void:
	var die := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.2, 2.2, 2.2)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.99, 0.96, 0.90)
	mat.roughness = 0.35
	bm.material = mat
	die.mesh = bm
	die.position = Vector3(0.0, 8.0, 0.0)
	die.visible = false
	add_child(die)
	_die_mesh = die


func _build_board_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 14
	add_child(layer)
	_ui_layer = layer

	# Tarjeta de estado superior (crema y dorado como GameHud)
	var top_cc := CenterContainer.new()
	top_cc.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_cc.offset_top = 100.0
	top_cc.offset_bottom = 144.0
	top_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(top_cc)

	var scard := PanelContainer.new()
	scard.add_theme_stylebox_override("panel", _make_parchment_style(14, 16, 6))
	top_cc.add_child(scard)
	var slbl := Label.new()
	slbl.add_theme_font_size_override("font_size", 16)
	slbl.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06))
	scard.add_child(slbl)
	_status_lbl = slbl

	# Banner de evento (castigo / atajo / premio)
	var ev_cc := CenterContainer.new()
	ev_cc.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ev_cc.offset_top = 156.0
	ev_cc.offset_bottom = 212.0
	ev_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ev_cc)

	var ecard := PanelContainer.new()
	var est := _make_parchment_style(16, 22, 10)
	est.bg_color = Color(0.99, 0.94, 0.80, 0.97)
	est.border_color = Color(0.88, 0.56, 0.14, 0.98)
	ecard.add_theme_stylebox_override("panel", est)
	ecard.visible = false
	ev_cc.add_child(ecard)
	var elbl := Label.new()
	elbl.add_theme_font_size_override("font_size", 22)
	elbl.add_theme_color_override("font_color", Color(0.24, 0.12, 0.04))
	ecard.add_child(elbl)
	_event_card = ecard
	_event_lbl = elbl

	# Botones abajo: Poderes (Escudo / Dado Doble) + botón principal TIRAR DADO
	var bot_cc := CenterContainer.new()
	bot_cc.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_cc.offset_top = -98.0
	bot_cc.offset_bottom = -22.0
	bot_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bot_cc)

	var bot_hb := HBoxContainer.new()
	bot_hb.add_theme_constant_override("separation", 12)
	bot_cc.add_child(bot_hb)

	var sbtn := Button.new()
	sbtn.custom_minimum_size = Vector2(148, 52)
	sbtn.add_theme_font_size_override("font_size", 15)
	sbtn.add_theme_color_override("font_color", Color(0.18, 0.12, 0.06))
	sbtn.add_theme_stylebox_override("normal", _make_parchment_style(14, 14, 8))
	sbtn.disabled = true
	bot_hb.add_child(sbtn)
	_shield_btn = sbtn

	var btn := Button.new()
	btn.text = "🎲  TIRAR DADO"
	btn.custom_minimum_size = Vector2(248, 60)
	btn.add_theme_font_size_override("font_size", 22)
	btn.add_theme_color_override("font_color", Color(0.20, 0.10, 0.04))
	var bst := _make_parchment_style(18, 26, 12)
	bst.bg_color = Color(0.99, 0.88, 0.58, 0.98)
	bst.border_color = Color(0.76, 0.50, 0.14, 1.0)
	btn.add_theme_stylebox_override("normal", bst)
	btn.pressed.connect(_on_roll_pressed)
	bot_hb.add_child(btn)
	_roll_btn = btn

	var dbtn := Button.new()
	dbtn.custom_minimum_size = Vector2(148, 52)
	dbtn.add_theme_font_size_override("font_size", 15)
	dbtn.add_theme_color_override("font_color", Color(0.18, 0.12, 0.06))
	dbtn.add_theme_stylebox_override("normal", _make_parchment_style(14, 14, 8))
	dbtn.pressed.connect(func() -> void:
		if _double_dice > 0 and not _busy:
			_use_double_next = not _use_double_next
			_update_power_buttons()
	)
	bot_hb.add_child(dbtn)
	_double_btn = dbtn
	_update_power_buttons()

	# Tarjeta de resultado final
	var r_cc := CenterContainer.new()
	r_cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	r_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(r_cc)

	var rcard := PanelContainer.new()
	rcard.custom_minimum_size = Vector2(390, 0)
	rcard.add_theme_stylebox_override("panel", _make_parchment_style(20, 28, 22))
	rcard.visible = false
	r_cc.add_child(rcard)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	rcard.add_child(vb)

	var rt := Label.new()
	rt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rt.add_theme_font_size_override("font_size", 28)
	rt.add_theme_color_override("font_color", Color(0.22, 0.56, 0.24))
	vb.add_child(rt)
	_result_title = rt

	var rd := Label.new()
	rd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rd.add_theme_font_size_override("font_size", 17)
	rd.add_theme_color_override("font_color", Color(0.26, 0.16, 0.08))
	vb.add_child(rd)
	_result_details = rd

	var again := Button.new()
	again.text = "VOLVER A JUGAR"
	again.custom_minimum_size = Vector2(0, 44)
	again.add_theme_font_size_override("font_size", 16)
	again.add_theme_color_override("font_color", Color(0.20, 0.10, 0.04))
	var ag_st := _make_parchment_style(12, 16, 8)
	ag_st.bg_color = Color(0.99, 0.88, 0.58, 0.98)
	again.add_theme_stylebox_override("normal", ag_st)
	again.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene()
	)
	vb.add_child(again)

	var hub := Button.new()
	hub.text = "VOLVER AL HUB"
	hub.custom_minimum_size = Vector2(0, 44)
	hub.add_theme_font_size_override("font_size", 16)
	hub.add_theme_color_override("font_color", Color(0.20, 0.10, 0.04))
	hub.add_theme_stylebox_override("normal", _make_parchment_style(12, 16, 8))
	hub.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file(RETURN_SCENE)
	)
	vb.add_child(hub)
	_result_card = rcard


func _update_power_buttons() -> void:
	if is_instance_valid(_shield_btn):
		_shield_btn.text = "🛡 Escudo: %d" % _shields
	if is_instance_valid(_double_btn):
		_double_btn.text = ("🎲 ×2 ACTIVO" if _use_double_next else "🎲 Doble: %d" % _double_dice)
		_double_btn.disabled = (_double_dice <= 0)
		var st := _make_parchment_style(14, 14, 8)
		if _use_double_next:
			st.bg_color = Color(0.99, 0.84, 0.44, 0.98)
		_double_btn.add_theme_stylebox_override("normal", st)


func _make_parchment_style(radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.98, 0.95, 0.89, 0.94)
	st.set_border_width_all(2)
	st.border_color = Color(0.79, 0.60, 0.23, 0.95)
	st.set_corner_radius_all(radius)
	st.shadow_color = Color(0.18, 0.10, 0.04, 0.25)
	st.shadow_size = 8
	st.shadow_offset = Vector2(0, 3)
	st.content_margin_left = pad_x
	st.content_margin_right = pad_x
	st.content_margin_top = pad_y
	st.content_margin_bottom = pad_y
	return st


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_on_roll_pressed()


func _on_roll_pressed() -> void:
	if _busy or _game_over:
		return
	if _player_skip:
		_player_skip = false
		await _show_event("⏳ Pierdes este turno por la trampa...")
		if not _is_multiplayer:
			await _run_rival_turn()
		return

	_busy = true
	_roll_btn.disabled = true
	var roll := randi_range(1, 6)
	if _use_double_next and _double_dice > 0:
		_double_dice -= 1
		_use_double_next = false
		_update_power_buttons()
		var r2 := randi_range(1, 6)
		roll += r2
		await _animate_die(roll)
		await _show_event("🎲 ¡DADO DOBLE! Sacaste %d" % roll)
	else:
		await _animate_die(roll)
		await _show_event("🎲 ¡Sacaste un %d!" % roll)
	var extra_turn := await _move_token_and_resolve(true, roll)
	if _is_multiplayer:
		var nm := get_node_or_null("/root/NakamaManager")
		if nm and nm.has_method("send_expedition_event"):
			nm.send_expedition_event("board_pos", "%s|%d" % [GameState.player_name, _player_tile])

	if _game_over:
		return
	if extra_turn:
		_busy = false
		_roll_btn.disabled = false
		_update_status_text()
		return
	if not _is_multiplayer:
		await _run_rival_turn()
	_busy = false
	_roll_btn.disabled = false
	_update_status_text()


func _run_rival_turn() -> void:
	if _game_over:
		return
	if _rival_skip:
		_rival_skip = false
		await _show_event("🦊 Zorro Rival pierde su turno!")
		return
	var roll := randi_range(1, 6)
	await _animate_die(roll)
	await _show_event("🦊 Zorro Rival sacó %d" % roll)
	var extra := await _move_token_and_resolve(false, roll)
	if extra and not _game_over:
		await _run_rival_turn()


func _animate_die(result: int) -> void:
	if not is_instance_valid(_die_mesh):
		return
	_die_mesh.visible = true
	var target := player.global_position if is_instance_valid(player) else Vector3.ZERO
	_die_mesh.global_position = target + Vector3(0.0, 5.5, 0.0)
	_play_sfx("jump")
	var tw := create_tween()
	tw.tween_property(_die_mesh, "rotation", Vector3(TAU * 2.0, TAU * 1.5, float(result) * 1.2), 0.65)
	await tw.finished
	await get_tree().create_timer(0.25).timeout
	_die_mesh.visible = false


func _move_token_and_resolve(is_player: bool, steps: int, allow_chain: bool = true) -> bool:
	var tok: Node3D = player if is_player else _rival_token
	var cur: int = _player_tile if is_player else _rival_tile
	var dir: int = 1 if steps >= 0 else -1
	var count: int = absi(steps)
	for _s in range(count):
		var nxt := clampi(cur + dir, 0, TOTAL_TILES)
		if nxt == cur:
			break
		cur = nxt
		var off := Vector3(-0.65, 0.45, 0.0) if is_player else Vector3(0.65, 0.45, 0.0)
		var dest := _tile_positions[cur] + off
		if is_instance_valid(tok):
			_play_sfx("jump")
			var tw := create_tween().set_parallel(true)
			tw.tween_property(tok, "global_position:x", dest.x, 0.24)
			tw.tween_property(tok, "global_position:z", dest.z, 0.24)
			var hop := create_tween()
			hop.tween_property(tok, "global_position:y", dest.y + 1.45, 0.12)
			hop.tween_property(tok, "global_position:y", dest.y, 0.12)
			await tw.finished
		if is_player:
			_player_tile = cur
		else:
			_rival_tile = cur
		_update_status_text()

	if cur >= TOTAL_TILES:
		_finish_game(is_player)
		return false

	# Comprobar casilla especial (castigo / atajo / monedas / turno extra), sin bucles infinitos
	if allow_chain and SPECIAL_TILES.has(cur):
		var info: Dictionary = SPECIAL_TILES[cur]
		var stype := str(info["type"])
		await _show_event(str(info["msg"]))
		if stype == "coins":
			if is_player:
				GameState.add_rewards(15, 30)
				MissionManager.session_score += 40
				hud.set_score(MissionManager.session_score)
				if randi() % 2 == 0:
					_shields += 1
				else:
					_double_dice += 1
				_update_power_buttons()
			_play_sfx("collect")
			return true
		elif stype == "bridge":
			_play_sfx("collect")
			var target_t: int = int(info["to"])
			var delta_t: int = target_t - cur
			return await _move_token_and_resolve(is_player, delta_t, false)
		elif stype == "swap":
			_play_sfx("alert")
			var tmp := _player_tile
			_player_tile = _rival_tile
			_rival_tile = tmp
			if is_instance_valid(player):
				player.global_position = _tile_positions[_player_tile] + Vector3(-0.65, 0.45, 0.0)
			if is_instance_valid(_rival_token):
				_rival_token.global_position = _tile_positions[_rival_tile] + Vector3(0.65, 0.45, 0.0)
			_update_status_text()
			return false
		elif stype == "boost":
			_play_sfx("collect")
			return await _move_token_and_resolve(is_player, int(info["val"]), false)
		elif stype == "back":
			if is_player and _shields > 0:
				_shields -= 1
				_update_power_buttons()
				_play_sfx("collect")
				await _show_event("🛡 ¡TU ESCUDO BLOQUEÓ LA TRAMPA!")
				return false
			_play_sfx("alert")
			return await _move_token_and_resolve(is_player, -int(info["val"]), false)
		elif stype == "skip":
			if is_player and _shields > 0:
				_shields -= 1
				_update_power_buttons()
				_play_sfx("collect")
				await _show_event("🛡 ¡TU ESCUDO EVITÓ PERDER TURNO!")
				return false
			_play_sfx("alert")
			if is_player:
				_player_skip = true
			else:
				_rival_skip = true
	return false


func _show_event(msg: String) -> void:
	if not is_instance_valid(_event_card) or not is_instance_valid(_event_lbl):
		return
	_event_lbl.text = msg
	_event_card.visible = true
	await get_tree().create_timer(1.05).timeout
	if is_instance_valid(_event_card):
		_event_card.visible = false


func _update_status_text() -> void:
	if not is_instance_valid(_status_lbl):
		return
	if _is_multiplayer:
		var extra := ""
		for k in _remote_tiles.keys():
			extra += "  ·  %s: %d" % [str(k), int(_remote_tiles[k])]
		_status_lbl.text = "Tú: casilla %d / %d%s" % [_player_tile, TOTAL_TILES, extra]
	else:
		_status_lbl.text = "Tú: casilla %d / %d   ·   🦊 Zorro Rival: %d / %d" % [_player_tile, TOTAL_TILES, _rival_tile, TOTAL_TILES]


func _on_net_event(ev: Dictionary) -> void:
	if str(ev.get("event", "")) != "board_pos":
		return
	var parts := str(ev.get("id", "")).split("|")
	if parts.size() >= 2:
		var rname: String = parts[0]
		var rtile: int = int(parts[1])
		_remote_tiles[rname] = rtile
		_update_status_text()
		if rtile >= TOTAL_TILES and not _game_over:
			_finish_game(false, rname)


func _finish_game(won: bool, winner_name: String = "Zorro Rival") -> void:
	_game_over = true
	_busy = true
	if is_instance_valid(_roll_btn):
		_roll_btn.disabled = true
	_play_sfx("victory" if won else "alert")
	if won:
		_spawn_victory_confetti()
	var reward := 120 if won else 30
	GameState.add_rewards(35 if won else 12, 60 if won else 15)
	GameState.matches_played += 1
	if won:
		GameState.wins += 1
		MissionManager.session_score += reward
		hud.set_score(MissionManager.session_score)
	GameState.record_match("CAMINO DEL BOSQUE", won, reward)
	if is_instance_valid(_result_card):
		_result_title.text = "🏆 ¡GANASTE LA CARRERA!" if won else ("¡Ganó %s!" % winner_name)
		_result_title.add_theme_color_override("font_color", Color(0.18, 0.56, 0.24) if won else Color(0.76, 0.22, 0.18))
		_result_details.text = "Llegaste a la casilla %d / %d\nRecompensa: +%d pts · +%d monedas" % [_player_tile, TOTAL_TILES, reward, 60 if won else 15]
		_result_card.visible = true


func _process(delta: float) -> void:
	_time_accum += delta
	for sp in _spinning_props:
		if is_instance_valid(sp):
			sp.rotate_y(delta * 2.5)
	if is_instance_valid(_board_cam) and is_instance_valid(player):
		var focus := Vector3(player.global_position.x * 0.25, 0.0, player.global_position.z * 0.25)
		_board_cam.position = _board_cam.position.lerp(focus + Vector3(0.0, 29.0, 28.0), 2.5 * delta)
		_board_cam.look_at(focus, Vector3.UP)


func _spawn_victory_confetti() -> void:
	if not is_instance_valid(player):
		return
	var cf := CPUParticles3D.new()
	cf.position = player.global_position + Vector3(0.0, 5.0, 0.0)
	cf.amount = 64
	cf.lifetime = 3.2
	cf.one_shot = false
	cf.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cf.emission_box_extents = Vector3(4.5, 0.5, 4.5)
	cf.direction = Vector3(0.0, -1.0, 0.0)
	cf.spread = 38.0
	cf.initial_velocity_min = 1.6
	cf.initial_velocity_max = 3.8
	cf.gravity = Vector3(0.0, -2.8, 0.0)
	var bm := BoxMesh.new()
	bm.size = Vector3(0.28, 0.08, 0.18)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.84, 0.18)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.72, 0.12)
	mat.emission_energy_multiplier = 1.2
	bm.material = mat
	cf.mesh = bm
	add_child(cf)


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
