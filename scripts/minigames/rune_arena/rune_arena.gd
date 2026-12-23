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
var _rune_label: Label3D = null
var _bonus_star: Area3D = null


func _ready() -> void:
	randomize()
	CelestialArenaBackdrop.attach_to(self)
	_crystal_base_y = sky_crystal_mesh.position.y
	_build_slabs()
	_build_sky_crystal_label()
	if NakamaManager.expedition_event_received.is_connected(_on_net_event) == false:
		NakamaManager.expedition_event_received.connect(_on_net_event)
	_start_round()


func _is_match_authority() -> bool:
	if NakamaManager.current_match_id.is_empty() or NakamaManager.session == null:
		return true
	var ids := NakamaManager.players_in_match.keys()
	ids.sort()
	return ids.is_empty() or str(ids[0]) == NakamaManager.session.user_id


func _build_sky_crystal_label() -> void:
	_rune_label = Label3D.new()
	_rune_label.position = Vector3(0, 1.75, 0)
	_rune_label.font_size = 76
	_rune_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rune_label.outline_size = 14
	sky_crystal_mesh.add_child(_rune_label)


func _build_slabs() -> void:
	for i in 4:
		var slab := StaticBody3D.new()
		slab.position = SLAB_OFFSETS[i]

		# Marco metálico elegante alrededor de cada losa
		var frame := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(5.55, 0.42, 5.55)
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = Color(0.82, 0.72, 0.42, 1.0)
		fmat.metallic = 0.75
		fmat.roughness = 0.30
		fm.material = fmat
		frame.mesh = fm
		frame.position.y = -0.06
		slab.add_child(frame)

		# Superficie rúnica brillante
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(5.1, 0.5, 5.1)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = RUNE_COLORS[i]["color"]
		mat.roughness = 0.35
		mat.emission_enabled = true
		mat.emission = RUNE_COLORS[i]["color"]
		mat.emission_energy_multiplier = 0.25
		bm.material = mat
		mi.mesh = bm
		slab.add_child(mi)

		var col := CollisionShape3D.new()
		var cs := BoxShape3D.new()
		cs.size = Vector3(5.2, 0.5, 5.2)
		col.shape = cs
		slab.add_child(col)

		var slab_lbl := Label3D.new()
		slab_lbl.position = Vector3(0, 0.72, 0)
		slab_lbl.font_size = 46
		slab_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		slab_lbl.outline_size = 12
		slab.add_child(slab_lbl)

		slabs_root.add_child(slab)
		_slabs.append(slab)
		_slab_mats.append(mat)
		_slab_labels.append(slab_lbl)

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
	_showing_result = false
	_warning_started = false
	_last_shown_sec = -1
	_phase_timer = maxf(1.8, 4.6 - float(_round_num - 1) * 0.38)

	if _is_match_authority():
		# A partir de la ronda 3, mezcla las posiciones de las runas para mayor emoción.
		if _round_num >= 3:
			_slab_rune_ids.shuffle()
		_target_slab_idx = randi() % 4
		_broadcast_round_state()
	_apply_current_round_visuals()


func _broadcast_round_state() -> void:
	if NakamaManager.current_match_id.is_empty():
		return
	var payload := JSON.stringify({
		"round": _round_num,
		"target": _target_slab_idx,
		"runes": _slab_rune_ids,
	})
	NakamaManager.send_expedition_event("rune_round", payload)


func _on_net_event(data: Dictionary) -> void:
	if str(data.get("event", "")) != "rune_round":
		return
	var parsed = JSON.parse_string(str(data.get("id", "")))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	_round_num = int(parsed.get("round", _round_num))
	_target_slab_idx = clampi(int(parsed.get("target", 0)), 0, 3)
	var raw_runes = parsed.get("runes", [])
	if typeof(raw_runes) == TYPE_ARRAY and raw_runes.size() == 4:
		_slab_rune_ids = [int(raw_runes[0]), int(raw_runes[1]), int(raw_runes[2]), int(raw_runes[3])]
	_apply_current_round_visuals()


func _apply_current_round_visuals() -> void:
	_apply_slab_runes()
	_target_rune_id = _slab_rune_ids[_target_slab_idx]

	# Dificultad progresiva: desde la ronda 4 las losas se encogen para exigir saltos más precisos.
	var slab_scale: float = 1.0
	if _round_num >= 4:
		slab_scale = maxf(0.68, 1.0 - float(_round_num - 3) * 0.08)

	for i in 4:
		var s := _slabs[i]
		s.visible = true
		s.position = SLAB_OFFSETS[i]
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

	var sym: String = str(info["symbol"])
	var rname: String = str(info["name"])
	if is_instance_valid(_rune_label):
		_rune_label.text = "%s %s" % [sym, rname]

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
	var extra: String = ""
	if _round_num >= 4:
		extra = "  ·  ¡Encoge + Mezcla!"
	elif _round_num >= 3:
		extra = "  ·  ¡Mezcla!"
	hud.set_objective("Ronda %d · %s %s (%ds) · Racha: %d%s" % [
		_round_num,
		str(info["symbol"]),
		str(info["name"]),
		shown_sec,
		_streak,
		extra,
	])


func _process(delta: float) -> void:
	_time_accum += delta
	if is_instance_valid(sky_crystal_mesh):
		sky_crystal_mesh.rotate_y(delta * (2.6 if _warning_started else 1.5))
		sky_crystal_mesh.position.y = _crystal_base_y + sin(_time_accum * 2.2) * 0.25

	if is_instance_valid(_bonus_star):
		_bonus_star.rotate_y(delta * 2.8)
		_bonus_star.position.y = 1.4 + sin(_time_accum * 3.5) * 0.22

	if _falling:
		return

	_phase_timer -= delta

	# Temblor de aviso en los últimos 1.2s antes de que caigan las losas incorrectas.
	if not _showing_result and _phase_timer <= 1.2:
		if not _warning_started:
			_warning_started = true
			AudioManager.play_sfx("alert")
		for i in 4:
			if i != _target_slab_idx:
				var jitter := Vector3(
					sin(_time_accum * 42.0 + float(i)) * 0.08,
					0.0,
					cos(_time_accum * 38.0 + float(i)) * 0.08
				)
				_slabs[i].position = SLAB_OFFSETS[i] + jitter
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

	# La losa correcta brilla y da un pequeño pulso de victoria manteniendo su escala actual.
	var win_slab := _slabs[_target_slab_idx]
	var base_scale: Vector3 = win_slab.scale
	_slab_mats[_target_slab_idx].emission_energy_multiplier = 1.4
	var wtw := create_tween()
	wtw.tween_property(win_slab, "scale", Vector3(base_scale.x * 1.05, 1.12, base_scale.z * 1.05), 0.14)
	wtw.tween_property(win_slab, "scale", base_scale, 0.18)

	# Las losas incorrectas caen suavemente al vacío.
	for i in 4:
		if i != _target_slab_idx:
			var s := _slabs[i]
			var col := s.get_child(2) as CollisionShape3D
			if col:
				col.set_deferred("disabled", true)
			var tw := create_tween()
			tw.tween_property(s, "position:y", -18.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(func() -> void:
				if is_instance_valid(s):
					s.visible = false
			)

	hud.set_objective("¡Losa correcta: %s %s!" % [
		str(RUNE_COLORS[_target_rune_id]["symbol"]),
		str(RUNE_COLORS[_target_rune_id]["name"]),
	])


func _award_round_victory() -> void:
	_streak += 1
	var coins_gain: int = mini(12 + _streak * 2, 28)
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
		var cleared: int = _streak
		AudioManager.play_sfx("alert")
		GameState.matches_played += 1
		if cleared >= 3:
			GameState.wins += 1
		GameState.record_match("LOSAS DE RUNAS 3D", cleared >= 3, cleared * 40)
		hud.set_objective("¡Caíste! Racha: %d rondas" % cleared)
		_show_result_overlay(cleared)


func _show_result_overlay(cleared: int) -> void:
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
	title.text = "¡CAÍSTE!"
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
