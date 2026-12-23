extends Node3D
## Losas de Runas 3D (Rune Memory Arena — Edición Mejorada):
## El cristal gigante muestra un símbolo y color; corre a la losa correcta antes de que
## tiemblen y caigan las demás. ¡Desde la ronda 3 las losas se mezclan y aparece un Bono Dorado!

const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"
const RUNE_COLORS := [
	{"name": "RUBÍ", "symbol": "◆", "color": Color(0.92, 0.24, 0.28, 1.0)},
	{"name": "ESMERALDA", "symbol": "✿", "color": Color(0.18, 0.82, 0.44, 1.0)},
	{"name": "ZAFIRO", "symbol": "≈", "color": Color(0.18, 0.58, 0.96, 1.0)},
	{"name": "ORO", "symbol": "☀", "color": Color(0.96, 0.74, 0.16, 1.0)},
]
const SLAB_OFFSETS := [
	Vector3(-3.3, 0.0, -3.3),
	Vector3(3.3, 0.0, -3.3),
	Vector3(-3.3, 0.0, 3.3),
	Vector3(3.3, 0.0, 3.3),
]

@onready var hud: CanvasLayer = $GameHud
@onready var slabs_root: Node3D = $SlabsRoot
@onready var sky_crystal_mesh: MeshInstance3D = $SkyCrystal
@onready var player: CharacterBody3D = $Player

var _slabs: Array[StaticBody3D] = []
var _slab_mats: Array[StandardMaterial3D] = []
var _slab_labels: Array[Label3D] = []
var _slab_rune_ids: Array[int] = [0, 1, 2, 3]

var _target_rune_id: int = 0
var _target_slab_idx: int = 0
var _round_num: int = 1
var _streak: int = 0
var _phase_timer: float = 4.6
var _showing_result: bool = false
var _falling: bool = false
var _warning_started: bool = false
var _time_accum: float = 0.0
var _last_shown_sec: int = -1
var _crystal_base_y: float = 5.2
const DIFFICULTY_CFG := {
	"easy": {
		"label": "FÁCIL",
		"times": [6.0, 5.2, 4.5, 3.8, 3.2],
		"swap_round": 99,
		"forbid_round": 99,
		"forbid_chance": 0.0,
		"shrink_round": 99,
		"min_scale": 1.0,
		"tilt_round": 99,
		"wind_round": 99,
		"coin_mult": 1.0,
	},
	"medium": {
		"label": "MEDIO",
		"times": [4.6, 3.8, 3.0, 2.2, 1.7],
		"swap_round": 3,
		"forbid_round": 4,
		"forbid_chance": 0.38,
		"shrink_round": 4,
		"min_scale": 0.64,
		"tilt_round": 4,
		"wind_round": 5,
		"coin_mult": 1.5,
	},
	"hard": {
		"label": "DIFÍCIL",
		"times": [3.4, 2.8, 2.3, 1.8, 1.4],
		"swap_round": 1,
		"forbid_round": 2,
		"forbid_chance": 0.55,
		"shrink_round": 2,
		"min_scale": 0.58,
		"tilt_round": 2,
		"wind_round": 2,
		"coin_mult": 2.2,
	},
}

var _difficulty: String = "medium"
var _started: bool = false
var _diff_overlay: CanvasLayer = null

var _round_duration: float = 4.6
var _is_forbidden: bool = false
var _swap_a: int = -1
var _swap_b: int = -1
var _swap_triggered: bool = false
var _wind_vec: Vector3 = Vector3.ZERO
var _beep_timer: float = 0.0
var _slab_home_pos: Array[Vector3] = []

var _rune_label: Label3D = null
var _bonus_star: Area3D = null
var _match_time_left: float = 90.0
var _crystal_ring: MeshInstance3D = null
var _crystal_bottom: MeshInstance3D = null


func _ready() -> void:
	randomize()
	CelestialArenaBackdrop.attach_to(self)
	_build_lava_floor()
	_build_arena_pillars()
	_decorate_return_platform()
	_crystal_base_y = sky_crystal_mesh.position.y
	_build_slabs()
	_build_sky_crystal_label()
	if NakamaManager.expedition_event_received.is_connected(_on_net_event) == false:
		NakamaManager.expedition_event_received.connect(_on_net_event)
	_show_difficulty_selector()


func _get_diff() -> Dictionary:
	return DIFFICULTY_CFG.get(_difficulty, DIFFICULTY_CFG["medium"])


func _get_round_time() -> float:
	var times: Array = _get_diff()["times"]
	return float(times[mini(_round_num - 1, times.size() - 1)])


func _set_safe_platform_active(active: bool) -> void:
	var safe := get_node_or_null("SafePlatform") as Node3D
	if safe == null:
		return
	safe.visible = active
	safe.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	var col := safe.get_node_or_null("Col") as CollisionShape3D
	if col:
		col.set_deferred("disabled", not active)


func _show_difficulty_selector() -> void:
	_started = false
	hud.timer_running = false
	if is_instance_valid(player):
		player.can_move = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var layer := CanvasLayer.new()
	layer.layer = 18
	add_child(layer)
	_diff_overlay = layer

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.08, 0.16, 0.65)
	layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(400, 0)
	var cst := StyleBoxFlat.new()
	cst.bg_color = Color(0.11, 0.10, 0.18, 0.96)
	cst.set_border_width_all(3)
	cst.border_color = Color(0.86, 0.68, 0.28, 0.96)
	cst.set_corner_radius_all(20)
	cst.content_margin_left = 26
	cst.content_margin_right = 26
	cst.content_margin_top = 22
	cst.content_margin_bottom = 22
	card.add_theme_stylebox_override("panel", cst)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var title := Label.new()
	title.text = "✦  LOSAS DE RUNAS 3D  ✦"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.98, 0.86, 0.48))
	vb.add_child(title)

	var sub := Label.new()
	sub.text = "Elige el nivel de dificultad:"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86))
	vb.add_child(sub)

	for opt in [
		{"key": "easy", "text": "🟢  FÁCIL  ·  Monedas ×1.0", "col": Color(0.18, 0.64, 0.36)},
		{"key": "medium", "text": "🟡  MEDIO  ·  Monedas ×1.5", "col": Color(0.86, 0.62, 0.14)},
		{"key": "hard", "text": "🔴  DIFÍCIL  ·  Monedas ×2.2", "col": Color(0.82, 0.22, 0.24)},
	]:
		var btn := Button.new()
		btn.text = str(opt["text"])
		btn.custom_minimum_size = Vector2(0, 48)
		btn.add_theme_font_size_override("font_size", 17)
		btn.add_theme_color_override("font_color", Color(1, 0.98, 0.94))
		var bs := StyleBoxFlat.new()
		bs.bg_color = opt["col"]
		bs.set_corner_radius_all(12)
		bs.border_width_bottom = 4
		bs.border_color = (opt["col"] as Color).darkened(0.32)
		btn.add_theme_stylebox_override("normal", bs)
		var dkey: String = str(opt["key"])
		btn.pressed.connect(func() -> void:
			_difficulty = dkey
			AudioManager.play_sfx("click")
			if is_instance_valid(_diff_overlay):
				_diff_overlay.queue_free()
				_diff_overlay = null
			_started = true
			hud.timer_running = true
			_set_safe_platform_active(false)
			if is_instance_valid(player):
				player.global_position = SLAB_OFFSETS[2] + Vector3(0.0, 1.1, 0.0)
				player.velocity = Vector3.ZERO
				player.can_move = true
			_start_round()
		)
		vb.add_child(btn)


func _build_lava_floor() -> void:
	# Cráter circular de lava volcánica (sin bordes cuadrados)
	var lava := MeshInstance3D.new()
	lava.name = "LavaFloor"
	var cm := CylinderMesh.new()
	cm.top_radius = 34.0
	cm.bottom_radius = 34.0
	cm.height = 0.35
	cm.radial_segments = 32
	var shader := load("res://assets/shaders/lava_magma.gdshader") as Shader
	if shader:
		var sm := ShaderMaterial.new()
		sm.shader = shader
		cm.material = sm
	lava.mesh = cm
	lava.position = Vector3(0.0, -8.4, 0.0)
	add_child(lava)

	# Luz cálida suave desde la lava
	var glow := OmniLight3D.new()
	glow.position = Vector3(0.0, -4.5, 0.0)
	glow.light_color = Color(1.0, 0.42, 0.12)
	glow.light_energy = 2.6
	glow.omni_range = 30.0
	add_child(glow)

	# Chispas / brasas subiendo lentamente desde la lava (liviano para Android)
	var embers := CPUParticles3D.new()
	embers.position = Vector3(0.0, -7.8, 0.0)
	embers.amount = 28
	embers.lifetime = 3.6
	embers.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	embers.emission_box_extents = Vector3(16.0, 0.3, 16.0)
	embers.direction = Vector3(0.0, 1.0, 0.0)
	embers.spread = 18.0
	embers.initial_velocity_min = 1.6
	embers.initial_velocity_max = 3.4
	embers.gravity = Vector3(0.0, 0.3, 0.0)
	var em := SphereMesh.new()
	em.radius = 0.09
	em.height = 0.18
	var emat := StandardMaterial3D.new()
	emat.albedo_color = Color(1.0, 0.72, 0.16)
	emat.emission_enabled = true
	emat.emission = Color(1.0, 0.48, 0.08)
	emat.emission_energy_multiplier = 2.0
	em.material = emat
	embers.mesh = em
	add_child(embers)


func _decorate_return_platform() -> void:
	var safe := get_node_or_null("SafePlatform") as Node3D
	if safe == null:
		return
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.88, 0.68, 0.24)
	mat_gold.metallic = 0.78
	mat_gold.roughness = 0.26

	var rim := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 2.68
	tm.outer_radius = 2.90
	tm.rings = 28
	tm.ring_segments = 8
	tm.material = mat_gold
	rim.mesh = tm
	rim.position.y = 0.26
	safe.add_child(rim)

	var portal_gem := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.36
	cm.height = 1.05
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.18, 0.86, 0.98)
	gmat.emission_enabled = true
	gmat.emission = Color(0.16, 0.82, 0.98)
	gmat.emission_energy_multiplier = 1.6
	cm.material = gmat
	portal_gem.mesh = cm
	portal_gem.position = Vector3(0.0, 1.9, 1.5)
	safe.add_child(portal_gem)

	var mat_post := StandardMaterial3D.new()
	mat_post.albedo_color = Color(0.24, 0.22, 0.28)
	var mat_glow := StandardMaterial3D.new()
	mat_glow.albedo_color = Color(1.0, 0.80, 0.32)
	mat_glow.emission_enabled = true
	mat_glow.emission = Color(1.0, 0.72, 0.22)
	mat_glow.emission_energy_multiplier = 1.9
	for sx in [-2.1, 2.1]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.14
		pm.bottom_radius = 0.18
		pm.height = 1.4
		pm.material = mat_post
		post.mesh = pm
		post.position = Vector3(sx, 0.95, 0.4)
		safe.add_child(post)
		var orb := MeshInstance3D.new()
		var om := SphereMesh.new()
		om.radius = 0.20
		om.height = 0.40
		om.material = mat_glow
		orb.mesh = om
		orb.position = Vector3(sx, 1.75, 0.4)
		safe.add_child(orb)


func _build_arena_pillars() -> void:
	# 4 columnas volcánicas con braseras encendidas enmarcando la arena
	var mat_stone := StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.24, 0.22, 0.28)
	mat_stone.roughness = 0.85
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.88, 0.68, 0.24)
	mat_gold.metallic = 0.75
	mat_gold.roughness = 0.28
	var mat_fire := StandardMaterial3D.new()
	mat_fire.albedo_color = Color(1.0, 0.68, 0.16)
	mat_fire.emission_enabled = true
	mat_fire.emission = Color(1.0, 0.46, 0.08)
	mat_fire.emission_energy_multiplier = 2.2

	for corner in [Vector3(-9.2, 0, -9.2), Vector3(9.2, 0, -9.2), Vector3(-9.2, 0, 9.2), Vector3(9.2, 0, 9.2)]:
		var pillar := Node3D.new()
		pillar.position = corner

		var shaft := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.58
		sm.bottom_radius = 0.82
		sm.height = 12.0
		sm.radial_segments = 8
		sm.material = mat_stone
		shaft.mesh = sm
		shaft.position.y = -3.0
		pillar.add_child(shaft)

		var cap := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.88
		cm.bottom_radius = 0.64
		cm.height = 0.65
		cm.radial_segments = 8
		cm.material = mat_gold
		cap.mesh = cm
		cap.position.y = 3.1
		pillar.add_child(cap)

		var flame := MeshInstance3D.new()
		var fm := SphereMesh.new()
		fm.radius = 0.46
		fm.height = 0.95
		fm.radial_segments = 8
		fm.rings = 5
		fm.material = mat_fire
		flame.mesh = fm
		flame.position.y = 3.8
		pillar.add_child(flame)

		add_child(pillar)


func _is_match_authority() -> bool:
	if NakamaManager.current_match_id.is_empty() or NakamaManager.session == null:
		return true
	var ids := NakamaManager.players_in_match.keys()
	ids.sort()
	return ids.is_empty() or str(ids[0]) == NakamaManager.session.user_id


func _build_sky_crystal_label() -> void:
	# Anillo dorado fino y amplio alrededor del cristal (sin atravesar las esquinas)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.62
	tm.outer_radius = 1.74
	tm.rings = 28
	tm.ring_segments = 10
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.96, 0.78, 0.24)
	rmat.metallic = 0.85
	rmat.roughness = 0.22
	rmat.emission_enabled = true
	rmat.emission = Color(0.95, 0.72, 0.18)
	rmat.emission_energy_multiplier = 0.45
	tm.material = rmat
	ring.mesh = tm
	ring.position.y = -0.85
	ring.rotation.x = 0.32
	sky_crystal_mesh.add_child(ring)
	_crystal_ring = ring

	# Punta inferior para convertir el cono en un cristal arcano de doble punta (con mismo material)
	var bottom := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 1.1
	bm.bottom_radius = 0.0
	bm.height = 1.6
	bottom.mesh = bm
	bottom.position.y = -2.0
	sky_crystal_mesh.add_child(bottom)
	_crystal_bottom = bottom

	_rune_label = Label3D.new()
	_rune_label.position = Vector3(0, 1.55, 0)
	_rune_label.font_size = 76
	_rune_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rune_label.outline_size = 16
	sky_crystal_mesh.add_child(_rune_label)


func _build_slabs() -> void:
	for i in 4:
		var slab := StaticBody3D.new()
		slab.position = SLAB_OFFSETS[i]

		# Medallón circular con borde dorado (cero cajas cuadradas)
		var frame := MeshInstance3D.new()
		var fm := CylinderMesh.new()
		fm.top_radius = 2.95
		fm.bottom_radius = 2.75
		fm.height = 0.42
		fm.radial_segments = 16
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = Color(0.84, 0.72, 0.36, 1.0)
		fmat.metallic = 0.78
		fmat.roughness = 0.28
		fm.material = fmat
		frame.mesh = fm
		frame.position.y = -0.06
		slab.add_child(frame)

		# Superficie rúnica circular brillante
		var mi := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 2.72
		bm.bottom_radius = 2.66
		bm.height = 0.5
		bm.radial_segments = 16
		var mat := StandardMaterial3D.new()
		mat.albedo_color = RUNE_COLORS[i]["color"]
		mat.roughness = 0.35
		mat.emission_enabled = true
		mat.emission = RUNE_COLORS[i]["color"]
		mat.emission_energy_multiplier = 0.28
		bm.material = mat
		mi.mesh = bm
		slab.add_child(mi)

		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = 2.85
		cs.height = 0.5
		col.shape = cs
		slab.add_child(col)

		# Base rocosa afilada debajo (estilo isla flotante orgánica)
		var slab_base := MeshInstance3D.new()
		var sbm := CylinderMesh.new()
		sbm.top_radius = 2.55
		sbm.bottom_radius = 0.65
		sbm.height = 1.9
		sbm.radial_segments = 10
		var sbmat := StandardMaterial3D.new()
		sbmat.albedo_color = Color(0.24, 0.23, 0.30)
		sbmat.roughness = 0.88
		sbm.material = sbmat
		slab_base.mesh = sbm
		slab_base.position.y = -1.15
		slab.add_child(slab_base)

		var rune_ring := MeshInstance3D.new()
		var rrm := TorusMesh.new()
		rrm.inner_radius = 1.55
		rrm.outer_radius = 1.76
		rrm.rings = 24
		rrm.ring_segments = 6
		rrm.material = fmat
		rune_ring.mesh = rrm
		rune_ring.position.y = 0.26
		slab.add_child(rune_ring)

		var slab_lbl := Label3D.new()
		slab_lbl.position = Vector3(0, 0.32, 0)
		slab_lbl.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
		slab_lbl.font_size = 76
		slab_lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		slab_lbl.outline_size = 18
		slab.add_child(slab_lbl)

		slabs_root.add_child(slab)
		_slabs.append(slab)
		_slab_mats.append(mat)
		_slab_labels.append(slab_lbl)
		_slab_home_pos.append(SLAB_OFFSETS[i])

	_apply_slab_runes()


func _apply_slab_runes() -> void:
	for i in 4:
		var r_id: int = _slab_rune_ids[i]
		var info: Dictionary = RUNE_COLORS[r_id]
		var mat := _slab_mats[i]
		mat.albedo_color = info["color"]
		mat.emission = info["color"]
		mat.emission_energy_multiplier = 0.28
		_slab_labels[i].text = "%s\n%s" % [info["symbol"], info["name"]]


func _start_round() -> void:
	var cfg := _get_diff()
	_showing_result = false
	_warning_started = false
	_swap_triggered = false
	_last_shown_sec = -1
	_beep_timer = 0.0
	_round_duration = _get_round_time()
	_phase_timer = _round_duration

	if _is_match_authority():
		if _round_num >= int(cfg["swap_round"]):
			_slab_rune_ids.shuffle()
		_target_slab_idx = randi() % 4
		_is_forbidden = (_round_num >= int(cfg["forbid_round"]) and randf() < float(cfg["forbid_chance"]))
		_swap_a = -1
		_swap_b = -1
		if _round_num >= int(cfg["swap_round"]):
			_swap_a = randi() % 4
			_swap_b = (_swap_a + 1 + randi() % 3) % 4
		_wind_vec = Vector3.ZERO
		if _round_num >= int(cfg["wind_round"]):
			var ang := randf() * TAU
			_wind_vec = Vector3(cos(ang), 0.0, sin(ang)) * minf(1.4 + float(_round_num - int(cfg["wind_round"])) * 0.25, 2.8)
		_broadcast_round_state()
	_apply_current_round_visuals()


func _broadcast_round_state() -> void:
	if NakamaManager.current_match_id.is_empty():
		return
	var payload := JSON.stringify({
		"diff": _difficulty,
		"round": _round_num,
		"target": _target_slab_idx,
		"runes": _slab_rune_ids,
		"forbidden": _is_forbidden,
		"swap_a": _swap_a,
		"swap_b": _swap_b,
		"wind_x": _wind_vec.x,
		"wind_z": _wind_vec.z,
	})
	NakamaManager.send_expedition_event("rune_round", payload)


func _on_net_event(data: Dictionary) -> void:
	if str(data.get("event", "")) != "rune_round":
		return
	var parsed = JSON.parse_string(str(data.get("id", "")))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	_difficulty = str(parsed.get("diff", _difficulty))
	_round_num = int(parsed.get("round", _round_num))
	_target_slab_idx = clampi(int(parsed.get("target", 0)), 0, 3)
	_is_forbidden = bool(parsed.get("forbidden", false))
	_swap_a = int(parsed.get("swap_a", -1))
	_swap_b = int(parsed.get("swap_b", -1))
	_swap_triggered = false
	_wind_vec = Vector3(float(parsed.get("wind_x", 0.0)), 0.0, float(parsed.get("wind_z", 0.0)))
	_round_duration = _get_round_time()
	_phase_timer = _round_duration
	var raw_runes = parsed.get("runes", [])
	if typeof(raw_runes) == TYPE_ARRAY and raw_runes.size() == 4:
		_slab_rune_ids = [int(raw_runes[0]), int(raw_runes[1]), int(raw_runes[2]), int(raw_runes[3])]
	_apply_current_round_visuals()


func _apply_current_round_visuals() -> void:
	_apply_slab_runes()
	_target_rune_id = _slab_rune_ids[_target_slab_idx]

	var cfg := _get_diff()
	var slab_scale: float = 1.0
	if _round_num >= int(cfg["shrink_round"]):
		slab_scale = maxf(float(cfg["min_scale"]), 1.0 - float(_round_num - int(cfg["shrink_round"]) + 1) * 0.08)

	for i in 4:
		var s := _slabs[i]
		s.visible = true
		_slab_home_pos[i] = SLAB_OFFSETS[i]
		s.position = SLAB_OFFSETS[i]
		s.rotation = Vector3.ZERO
		s.scale = Vector3(slab_scale, 1.0, slab_scale)
		var col := s.get_child(2) as CollisionShape3D
		if col:
			col.disabled = false
		_slab_mats[i].emission_energy_multiplier = 0.28

	# Actualiza el cristal del cielo
	var info: Dictionary = RUNE_COLORS[_target_rune_id]
	var sm := StandardMaterial3D.new()
	sm.albedo_color = info["color"]
	sm.emission_enabled = true
	sm.emission = info["color"]
	sm.emission_energy_multiplier = 1.65
	sky_crystal_mesh.material_override = sm
	if is_instance_valid(_crystal_bottom):
		_crystal_bottom.material_override = sm

	var sym: String = str(info["symbol"])
	var rname: String = str(info["name"])
	if is_instance_valid(_rune_label):
		if _is_forbidden:
			_rune_label.text = "⚠ ¡NO! %s %s" % [sym, rname]
			_rune_label.modulate = Color(1.0, 0.25, 0.25, 1.0)
		else:
			_rune_label.text = "%s %s" % [sym, rname]
			_rune_label.modulate = Color(1.0, 1.0, 1.0, 1.0)

	_spawn_bonus_star()
	_update_round_hud()


func _spawn_bonus_star() -> void:
	if is_instance_valid(_bonus_star):
		_bonus_star.queue_free()
		_bonus_star = null

	# Aparece desde la ronda 2 como riesgo/recompensa en una losa al azar.
	if _round_num < 2:
		return

	var star_slab_idx: int = randi() % 4
	var star := Area3D.new()
	star.position = SLAB_OFFSETS[star_slab_idx] + Vector3(0.0, 1.4, 0.0)

	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.42
	sm.height = 0.84
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.86, 0.22, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.78, 0.14, 1.0)
	mat.emission_energy_multiplier = 2.0
	mat.metallic = 0.8
	mat.roughness = 0.2
	sm.material = mat
	mi.mesh = sm
	star.add_child(mi)

	var lbl := Label3D.new()
	lbl.text = "★ +10"
	lbl.position = Vector3(0, 0.78, 0)
	lbl.font_size = 38
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	star.add_child(lbl)

	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.85
	col.shape = sp
	star.add_child(col)

	star.body_entered.connect(func(body: Node3D) -> void:
		if body is CharacterBody3D and is_instance_valid(star):
			star.set_deferred("monitoring", false)
			star.queue_free()
			MissionManager.session_score += 30
			GameState.total_score += 30
			GameState.add_rewards(10, 10)
			if body.has_method("apply_speed_boost"):
				body.apply_speed_boost(1.35, 2.2)
			AudioManager.play_sfx("collect")
			hud.set_score(MissionManager.session_score)
	)
	add_child(star)
	_bonus_star = star


func _update_round_hud() -> void:
	var info: Dictionary = RUNE_COLORS[_target_rune_id]
	var shown_sec: int = maxi(int(ceil(_phase_timer)), 0)
	var tags: Array[String] = []
	if _is_forbidden:
		tags.append("¡NO PISAR %s!" % str(info["name"]))
	if _round_num >= 3:
		tags.append("🔀")
	if _round_num >= 4:
		tags.append("📏")
	if _wind_vec.length() > 0.1:
		tags.append("💨 VIENTO")
	var extra: String = (" · " + " ".join(tags)) if not tags.is_empty() else ""
	var prefix := "⚠ ¡NO! " if _is_forbidden else ""
	hud.set_objective("Ronda %d · %s%s %s (%ds) · Tiempo: %ds · Racha: %d%s" % [
		_round_num,
		prefix,
		str(info["symbol"]),
		str(info["name"]),
		shown_sec,
		maxi(int(ceil(_match_time_left)), 0),
		_streak,
		extra,
	])


func _process(delta: float) -> void:
	_time_accum += delta
	if is_instance_valid(sky_crystal_mesh):
		sky_crystal_mesh.rotate_y(delta * (2.6 if _warning_started else 1.5))
		sky_crystal_mesh.position.y = _crystal_base_y + sin(_time_accum * 2.2) * 0.25
	if is_instance_valid(_crystal_ring):
		_crystal_ring.rotate_z(delta * 1.4)

	if is_instance_valid(_bonus_star):
		_bonus_star.rotate_y(delta * 2.8)
		_bonus_star.position.y = 1.4 + sin(_time_accum * 3.5) * 0.22

	if _falling or not _started:
		return

	_match_time_left -= delta
	if _match_time_left <= 0.0:
		_falling = true
		hud.timer_running = false
		_set_safe_platform_active(true)
		if is_instance_valid(player):
			player.can_move = false
		AudioManager.play_sfx("victory")
		GameState.wins += 1
		GameState.matches_played += 1
		GameState.add_rewards(60, 45)
		GameState.record_match("LOSAS DE RUNAS 3D", true, MissionManager.session_score)
		_show_result_overlay(_streak, "¡TIEMPO COMPLETADO!")
		return

	_phase_timer -= delta

	# Ráfagas de viento lateral desde la ronda 5 (sincronizado con el host)
	if not _showing_result and _wind_vec.length() > 0.1 and is_instance_valid(player) and player.can_move:
		player.global_position += _wind_vec * delta

	# Intercambio rápido de 2 losas deslizándose en el aire (juego de trileros)
	if not _showing_result and not _swap_triggered and _swap_a >= 0 and _swap_b >= 0 and _swap_a != _swap_b and _phase_timer <= _round_duration * 0.56:
		_swap_triggered = true
		var pos_a: Vector3 = _slab_home_pos[_swap_a]
		var pos_b: Vector3 = _slab_home_pos[_swap_b]
		_slab_home_pos[_swap_a] = pos_b
		_slab_home_pos[_swap_b] = pos_a
		var tw_a := create_tween()
		tw_a.tween_property(_slabs[_swap_a], "position", (pos_a + pos_b) * 0.5 + Vector3(0, 0.9, 0), 0.22).set_trans(Tween.TRANS_QUAD)
		tw_a.tween_property(_slabs[_swap_a], "position", pos_b, 0.22).set_trans(Tween.TRANS_QUAD)
		var tw_b := create_tween()
		tw_b.tween_property(_slabs[_swap_b], "position", (pos_a + pos_b) * 0.5 - Vector3(0, 0.3, 0), 0.22).set_trans(Tween.TRANS_QUAD)
		tw_b.tween_property(_slabs[_swap_b], "position", pos_a, 0.22).set_trans(Tween.TRANS_QUAD)

	# Inclinación progresiva suave según nivel de dificultad
	var tilt_start := int(_get_diff()["tilt_round"])
	if not _showing_result and _round_num >= tilt_start:
		var tilt_amp := minf(0.04 + float(_round_num - tilt_start) * 0.018, 0.11)
		for i in 4:
			_slabs[i].rotation.z = sin(_time_accum * 2.4 + float(i) * 1.3) * tilt_amp
			_slabs[i].rotation.x = cos(_time_accum * 2.0 + float(i) * 0.9) * tilt_amp * 0.7

	# Temblor y beep acelerado en los últimos 1.2s antes de que caigan las losas.
	if not _showing_result and _phase_timer <= 1.2:
		if not _warning_started:
			_warning_started = true
		_beep_timer -= delta
		if _beep_timer <= 0.0:
			AudioManager.play_sfx("alert")
			_beep_timer = lerpf(0.18, 0.42, clampf(_phase_timer / 1.2, 0.0, 1.0))
		for i in 4:
			var is_danger := (i == _target_slab_idx) if _is_forbidden else (i != _target_slab_idx)
			if is_danger:
				var jitter := Vector3(
					sin(_time_accum * 42.0 + float(i)) * 0.08,
					0.0,
					cos(_time_accum * 38.0 + float(i)) * 0.08
				)
				_slabs[i].position = _slab_home_pos[i] + jitter
				_slab_mats[i].emission_energy_multiplier = 0.06

	if not _showing_result:
		var shown_sec: int = maxi(int(ceil(_phase_timer)), 0)
		if shown_sec != _last_shown_sec:
			_last_shown_sec = shown_sec
			_update_round_hud()

	if _phase_timer <= 0.0:
		if not _showing_result:
			_reveal_round_result()
		else:
			if not _falling:
				_award_round_victory()
				_round_num += 1
				_start_round()


func _reveal_round_result() -> void:
	_showing_result = true
	_phase_timer = 1.65

	for i in 4:
		var s := _slabs[i]
		var falls := (i == _target_slab_idx) if _is_forbidden else (i != _target_slab_idx)
		if not falls:
			var base_scale: Vector3 = s.scale
			_slab_mats[i].emission_energy_multiplier = 1.4
			var wtw := create_tween()
			wtw.tween_property(s, "scale", Vector3(base_scale.x * 1.05, 1.12, base_scale.z * 1.05), 0.14)
			wtw.tween_property(s, "scale", base_scale, 0.18)
		else:
			var col := s.get_child(2) as CollisionShape3D
			if col:
				col.set_deferred("disabled", true)
			var tw := create_tween()
			tw.tween_property(s, "position:y", -18.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(func() -> void:
				if is_instance_valid(s):
					s.visible = false
			)

	if _is_forbidden:
		hud.set_objective("¡CAYÓ %s %s (PROHIBIDA)!" % [
			str(RUNE_COLORS[_target_rune_id]["symbol"]),
			str(RUNE_COLORS[_target_rune_id]["name"]),
		])
	else:
		hud.set_objective("¡Losa correcta: %s %s!" % [
			str(RUNE_COLORS[_target_rune_id]["symbol"]),
			str(RUNE_COLORS[_target_rune_id]["name"]),
		])


func _award_round_victory() -> void:
	_streak += 1
	var mult := float(_get_diff()["coin_mult"])
	var coins_gain: int = int(roundf(mini(12 + _streak * 2, 28) * mult))
	var pts_gain: int = 40 + (_streak - 1) * 10
	MissionManager.session_score += pts_gain
	GameState.total_score += pts_gain
	GameState.add_rewards(12, coins_gain)
	AudioManager.play_sfx("victory" if _streak % 3 == 0 else "collect")
	hud.set_score(MissionManager.session_score)
	hud.set_objective("¡Ronda %d superada! +%d monedas · Racha %d" % [_round_num, coins_gain, _streak])


func _on_fall_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and not _falling:
		_falling = true
		hud.timer_running = false
		if is_instance_valid(player):
			player.can_move = false
			player.velocity = Vector3.ZERO
			player.global_position.y = -8.15
			player.set_physics_process(false)
			if player.has_method("play_void_fall_anim"):
				player.play_void_fall_anim()
		var cleared: int = _streak
		AudioManager.play_sfx("alert")
		GameState.matches_played += 1
		if cleared >= 3:
			GameState.wins += 1
		GameState.record_match("LOSAS DE RUNAS 3D", cleared >= 3, cleared * 40)
		hud.set_objective("¡Caíste en la lava! Racha: %d rondas" % cleared)
		_show_result_overlay(cleared, "¡CAÍSTE EN LA LAVA!")


func _show_result_overlay(cleared: int, heading: String = "¡CAÍSTE EN LA LAVA!") -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.04, 0.07, 0.14, 0.62)
	layer.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(360, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.98, 0.96, 0.91, 0.97)
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 4
	style.border_color = Color(0.84, 0.68, 0.30, 0.95)
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_right = 18
	style.corner_radius_bottom_left = 18
	style.content_margin_left = 24
	style.content_margin_top = 20
	style.content_margin_right = 24
	style.content_margin_bottom = 20
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	var title := Label.new()
	title.text = heading
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.16, 0.24, 0.40, 1.0))
	vbox.add_child(title)

	var details := Label.new()
	details.text = "Rondas superadas: %d\nPuntos de sesión: %d pts" % [cleared, MissionManager.session_score]
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.add_theme_font_size_override("font_size", 17)
	details.add_theme_color_override("font_color", Color(0.24, 0.18, 0.12, 1.0))
	vbox.add_child(details)

	var retry_btn := Button.new()
	retry_btn.custom_minimum_size = Vector2(0, 46)
	retry_btn.text = "↻  Jugar de nuevo"
	retry_btn.add_theme_color_override("font_color", Color(1, 0.98, 0.94))
	var r_st := StyleBoxFlat.new()
	r_st.bg_color = Color(0.18, 0.64, 0.36)
	r_st.set_corner_radius_all(12)
	r_st.border_width_bottom = 4
	r_st.border_color = Color(0.10, 0.42, 0.22)
	retry_btn.add_theme_stylebox_override("normal", r_st)
	retry_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene()
	)
	vbox.add_child(retry_btn)

	var hub_btn := Button.new()
	hub_btn.custom_minimum_size = Vector2(0, 46)
	hub_btn.text = "🏛  Volver al Hub"
	hub_btn.add_theme_color_override("font_color", Color(1, 0.98, 0.94))
	var h_st := StyleBoxFlat.new()
	h_st.bg_color = Color(0.18, 0.48, 0.78)
	h_st.set_corner_radius_all(12)
	h_st.border_width_bottom = 4
	h_st.border_color = Color(0.10, 0.30, 0.52)
	hub_btn.add_theme_stylebox_override("normal", h_st)
	hub_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file(RETURN_SCENE)
	)
	vbox.add_child(hub_btn)


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
