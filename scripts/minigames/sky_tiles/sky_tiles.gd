extends Node3D
## Baldosas Celestiales (Hex-Drop Celestial Survival):
## 5 pisos circulares de HEXÁGONOS estilo panal flotando en el cielo.
## Incluye Baldosas Trampolín (salto alto), Baldosas Turbo (velocidad) y Estrellas Doradas.

const HEX_RADIUS := 1.48
const ARENA_RADIUS := 8.8
const HEX_COLS := 9
const HEX_ROWS := 9
const NUM_LAYERS := 5
const LAYER_STEP_Y := 5.5
const TOP_LAYER_Y := 22.0
const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"

const LAYER_PALETTE := [
	{"name": "Cielo", "a": Color(0.20, 0.76, 0.94, 1.0), "b": Color(0.28, 0.86, 0.82, 1.0), "break": 0.72, "gap": 0.00},
	{"name": "Esmeralda", "a": Color(0.20, 0.78, 0.48, 1.0), "b": Color(0.32, 0.86, 0.56, 1.0), "break": 0.62, "gap": 0.08},
	{"name": "Dorado", "a": Color(0.92, 0.74, 0.20, 1.0), "b": Color(0.98, 0.82, 0.30, 1.0), "break": 0.54, "gap": 0.14},
	{"name": "Coral", "a": Color(0.94, 0.48, 0.28, 1.0), "b": Color(0.98, 0.58, 0.36, 1.0), "break": 0.46, "gap": 0.20},
	{"name": "Amatista", "a": Color(0.68, 0.34, 0.92, 1.0), "b": Color(0.78, 0.44, 0.98, 1.0), "break": 0.40, "gap": 0.26},
]

const SPECIAL_TURBO := "turbo"
const SPECIAL_BOUNCE := "bounce"
const SPECIAL_NORMAL := "normal"

@onready var hud: CanvasLayer = $GameHud
@onready var player: CharacterBody3D = $Player
@onready var tiles_root: Node3D = $TilesRoot

var _tiles_by_id: Dictionary = {} # tile_id -> { "node": StaticBody3D, "mat": StandardMaterial3D, "break": float, "type": String }
var _stars: Array[Area3D] = []
var _alive: bool = true
var _survived_time: float = 0.0
var _reward_timer: float = 0.0
var _time_accum: float = 0.0
var _tiles_broken: int = 0
var _stars_collected: int = 0
var _current_layer: int = 1
var _last_hud_sec: int = -1


func _ready() -> void:
	randomize()
	CelestialArenaBackdrop.attach_to(self)
	if not NakamaManager.expedition_event_received.is_connected(_on_net_event):
		NakamaManager.expedition_event_received.connect(_on_net_event)
	_build_tower()
	_update_hud()


func _build_tower() -> void:
	for ch in tiles_root.get_children():
		ch.queue_free()
	_tiles_by_id.clear()
	_stars.clear()

	var dx: float = HEX_RADIUS * sqrt(3.0) * 1.04
	var dz: float = HEX_RADIUS * 1.5 * 1.04
	var half_c: float = (HEX_COLS - 1) * 0.5
	var half_r: float = (HEX_ROWS - 1) * 0.5

	for layer_idx in NUM_LAYERS:
		var layer_info: Dictionary = LAYER_PALETTE[layer_idx]
		var layer_y: float = TOP_LAYER_Y - float(layer_idx) * LAYER_STEP_Y
		var gap_chance: float = float(layer_info["gap"])
		var break_delay: float = float(layer_info["break"])

		# Anillo decorativo luminoso para marcar la profundidad de cada piso
		_spawn_floor_ring(layer_y - 0.1, layer_info["a"])

		for r in HEX_ROWS:
			for c in HEX_COLS:
				var row_offset: float = (0.5 * dx) if (r % 2 == 1) else 0.0
				var px: float = (float(c) - half_c) * dx + row_offset
				var pz: float = (float(r) - half_r) * dz
				var dist: float = Vector2(px, pz).length()

				# Forma circular de panal (más elegante y sin esquinas cuadradas)
				if dist > ARENA_RADIUS:
					continue

				# Garantiza plataforma segura en el centro del piso superior
				var is_center := (dist < 1.3 and layer_idx == 0)
				if not is_center and gap_chance > 0.0 and randf() < gap_chance:
					continue

				# Asigna baldosas especiales (trampolín / turbo) para hacerlo más loco y divertido
				var tile_type := SPECIAL_NORMAL
				if not is_center:
					var roll: float = randf()
					if roll < 0.06:
						tile_type = SPECIAL_BOUNCE
					elif roll < 0.13:
						tile_type = SPECIAL_TURBO

				var tile_id := "H%d_%d_%d" % [layer_idx, r, c]
				var tile_pos := Vector3(px, layer_y, pz)
				_create_hex_tile(tile_id, tile_pos, layer_info, r + c, break_delay, tile_type)

				# Esparce algunas Estrellas Doradas flotantes en el camino
				if not is_center and tile_type == SPECIAL_NORMAL and randf() < 0.045:
					_spawn_star(tile_pos + Vector3(0.0, 1.35, 0.0))


func _spawn_floor_ring(y_pos: float, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = ARENA_RADIUS + 0.35
	tm.outer_radius = ARENA_RADIUS + 0.62
	tm.rings = 32
	tm.ring_segments = 8
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.7
	mat.roughness = 0.3
	tm.material = mat
	mi.mesh = tm
	mi.position = Vector3(0.0, y_pos, 0.0)
	tiles_root.add_child(mi)


func _create_hex_tile(tile_id: String, pos: Vector3, layer_info: Dictionary, parity: int, break_delay: float, tile_type: String) -> void:
	var tile := StaticBody3D.new()
	tile.name = tile_id
	tile.position = pos

	# Cuerpo hexagonal
	var mesh_inst := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = HEX_RADIUS * 0.96
	hm.bottom_radius = HEX_RADIUS * 0.88
	hm.height = 0.36
	hm.radial_segments = 6

	var mat := StandardMaterial3D.new()
	if tile_type == SPECIAL_BOUNCE:
		mat.albedo_color = Color(0.18, 0.94, 0.54, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.14, 0.90, 0.48, 1.0)
		mat.emission_energy_multiplier = 0.9
		mat.roughness = 0.25
	elif tile_type == SPECIAL_TURBO:
		mat.albedo_color = Color(0.16, 0.90, 1.0, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.12, 0.80, 1.0, 1.0)
		mat.emission_energy_multiplier = 0.9
		mat.roughness = 0.25
	else:
		mat.albedo_color = layer_info["a"] if parity % 2 == 0 else layer_info["b"]
		mat.roughness = 0.36
	hm.material = mat
	mesh_inst.mesh = hm
	tile.add_child(mesh_inst)

	# Colisión hexagonal exacta (cilindro de 6 caras o radio inscrito)
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = HEX_RADIUS * 0.90
	cs.height = 0.36
	col.shape = cs
	tile.add_child(col)

	# Etiqueta visual para baldosas especiales
	if tile_type != SPECIAL_NORMAL:
		var lbl := Label3D.new()
		lbl.text = "⬆" if tile_type == SPECIAL_BOUNCE else "⚡"
		lbl.position = Vector3(0.0, 0.48, 0.0)
		lbl.font_size = 48
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.outline_size = 8
		tile.add_child(lbl)

	# Trigger al pisar la baldosa
	var area := Area3D.new()
	var acol := CollisionShape3D.new()
	var acs := CylinderShape3D.new()
	acs.radius = HEX_RADIUS * 0.82
	acs.height = 0.65
	acol.shape = acs
	area.position = Vector3(0.0, 0.36, 0.0)
	area.add_child(acol)
	area.body_entered.connect(_on_tile_stepped.bind(tile_id))
	tile.add_child(area)

	tiles_root.add_child(tile)
	_tiles_by_id[tile_id] = {"node": tile, "mat": mat, "break": break_delay, "type": tile_type}


func _spawn_star(pos: Vector3) -> void:
	var star := Area3D.new()
	star.position = pos
	star.set_meta("base_y", pos.y)

	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.36
	sm.height = 0.72
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.86, 0.22, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.78, 0.14, 1.0)
	mat.emission_energy_multiplier = 1.9
	mat.metallic = 0.85
	mat.roughness = 0.2
	sm.material = mat
	mi.mesh = sm
	star.add_child(mi)

	var lbl := Label3D.new()
	lbl.text = "★"
	lbl.position = Vector3(0.0, 0.65, 0.0)
	lbl.font_size = 44
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	star.add_child(lbl)

	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.8
	col.shape = sp
	star.add_child(col)

	star.body_entered.connect(func(body: Node3D) -> void:
		if body is CharacterBody3D and is_instance_valid(star):
			star.set_deferred("monitoring", false)
			star.queue_free()
			_stars_collected += 1
			MissionManager.session_score += 40
			GameState.total_score += 40
			GameState.add_rewards(12, 15)
			_play_sfx("collect")
			hud.set_score(MissionManager.session_score)
	)
	tiles_root.add_child(star)
	_stars.append(star)


func _on_tile_stepped(body: Node3D, tile_id: String) -> void:
	if not (body is CharacterBody3D):
		return
	var tile_type := ""
	if _tiles_by_id.has(tile_id):
		tile_type = str(_tiles_by_id[tile_id]["type"])
	if _trigger_tile_drop(tile_id, true):
		_tiles_broken += 1
		if tile_type == SPECIAL_BOUNCE:
			body.velocity.y = 11.2
			_play_sfx("jump")
		elif tile_type == SPECIAL_TURBO and body.has_method("apply_speed_boost"):
			body.apply_speed_boost(1.42, 2.5)
			_play_sfx("collect")
		NakamaManager.send_expedition_event("sky_tile", tile_id)


func _on_net_event(data: Dictionary) -> void:
	if str(data.get("event", "")) == "sky_tile":
		_trigger_tile_drop(str(data.get("id", "")), false)


func _trigger_tile_drop(tile_id: String, is_local: bool) -> bool:
	if not _tiles_by_id.has(tile_id):
		return false
	var entry: Dictionary = _tiles_by_id[tile_id]
	var tile := entry["node"] as StaticBody3D
	if not is_instance_valid(tile) or tile.has_meta("falling"):
		return false

	tile.set_meta("falling", true)
	var mat := entry["mat"] as StandardMaterial3D
	var break_delay: float = float(entry["break"])
	var base_pos: Vector3 = tile.position

	# Aviso visual: se enciende naranja brillante y tiembla antes de caer.
	mat.albedo_color = Color(1.0, 0.44, 0.14, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.34, 0.10, 1.0)
	mat.emission_energy_multiplier = 1.25
	if is_local:
		_play_sfx("click")

	var tw := create_tween()
	tw.tween_property(tile, "position:x", base_pos.x + 0.08, break_delay * 0.25)
	tw.tween_property(tile, "position:x", base_pos.x - 0.08, break_delay * 0.25)
	tw.tween_property(tile, "position:x", base_pos.x + 0.06, break_delay * 0.25)
	tw.tween_property(tile, "position:x", base_pos.x, break_delay * 0.25)
	tw.tween_callback(func() -> void:
		if is_instance_valid(tile):
			var col := tile.get_child(1) as CollisionShape3D
			if col:
				col.set_deferred("disabled", true)
	)
	tw.tween_property(tile, "position:y", base_pos.y - 10.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if is_instance_valid(tile):
			tile.queue_free()
	)
	return true


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _compute_current_layer() -> int:
	if not is_instance_valid(player):
		return 1
	var py: float = player.global_position.y
	var idx: int = int(round((TOP_LAYER_Y - py) / LAYER_STEP_Y))
	return clampi(idx + 1, 1, NUM_LAYERS)


func _update_hud() -> void:
	var layer_name: String = str(LAYER_PALETTE[_current_layer - 1]["name"])
	hud.set_objective("Piso %d/%d (%s) · ★ %d · %ds" % [
		_current_layer,
		NUM_LAYERS,
		layer_name,
		_stars_collected,
		int(_survived_time),
	])


func _process(delta: float) -> void:
	_time_accum += delta
	for star in _stars:
		if is_instance_valid(star):
			star.rotate_y(delta * 2.4)
			var base_y: float = float(star.get_meta("base_y"))
			star.position.y = base_y + sin(_time_accum * 3.0 + star.position.x) * 0.22

	if not _alive:
		return

	_survived_time += delta
	_reward_timer += delta
	var next_layer: int = _compute_current_layer()
	if next_layer > _current_layer:
		_current_layer = next_layer
		_play_sfx("alert")
		hud.set_objective("¡Bajaste al Piso %d/%d (%s)!" % [
			_current_layer,
			NUM_LAYERS,
			str(LAYER_PALETTE[_current_layer - 1]["name"]),
		])

	if _reward_timer >= 10.0:
		_reward_timer = 0.0
		MissionManager.session_score += 35
		GameState.total_score += 35
		GameState.add_rewards(10, 10)
		_play_sfx("collect")
		hud.set_score(MissionManager.session_score)

	var shown_sec: int = int(_survived_time)
	if shown_sec != _last_hud_sec:
		_last_hud_sec = shown_sec
		_update_hud()


func _on_fall_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and _alive:
		_alive = false
		hud.timer_running = false
		var won: bool = _survived_time >= 35.0
		_play_sfx("victory" if won else "alert")
		if body.has_method("play_void_fall_anim"):
			body.play_void_fall_anim()
		GameState.matches_played += 1
		if won:
			GameState.wins += 1
		GameState.record_match("BALDOSAS CELESTIALES", won, int(_survived_time) * 5)
		hud.set_objective("¡Caíste! Tiempo: %ds · Piso %d/%d" % [int(_survived_time), _current_layer, NUM_LAYERS])
		_show_result_overlay(won)


func _show_result_overlay(won: bool) -> void:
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
	title.text = "¡GRAN RÉCORD!" if won else "¡CAÍSTE!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.16, 0.24, 0.40, 1.0))
	vbox.add_child(title)

	var details := Label.new()
	details.text = "Tiempo sobrevivido: %d s\nPiso alcanzado: %d / %d\nBaldosas pisadas: %d  ·  ★ %d" % [
		int(_survived_time),
		_current_layer,
		NUM_LAYERS,
		_tiles_broken,
		_stars_collected,
	]
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.add_theme_font_size_override("font_size", 17)
	details.add_theme_color_override("font_color", Color(0.24, 0.18, 0.12, 1.0))
	vbox.add_child(details)

	var retry_btn := Button.new()
	retry_btn.custom_minimum_size = Vector2(0, 44)
	retry_btn.text = "↻  Jugar de nuevo"
	retry_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene()
	)
	vbox.add_child(retry_btn)

	var hub_btn := Button.new()
	hub_btn.custom_minimum_size = Vector2(0, 44)
	hub_btn.text = "🏛  Volver al Hub"
	hub_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file(RETURN_SCENE)
	)
	vbox.add_child(hub_btn)


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
