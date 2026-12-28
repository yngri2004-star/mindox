extends Node3D
## Tiro al Blanco Mágico / Orbes (Orb Target — Edición Desafío):
## Activa los orbes en secuencia mientras se mueven, evita los Orbes Trampa rojos,
## no toques el número equivocado y atrapa el Orbe Dorado Relámpago (+5s + turbo).

const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"
const ORB_SPOTS := [
	Vector3(-5.0, 1.35, 2.5),
	Vector3(5.0, 1.35, 2.5),
	Vector3(-5.4, 1.9, -4.0),
	Vector3(5.4, 1.9, -4.0),
	Vector3(0.0, 2.35, -7.5),
]
const TRAP_SPOTS := [
	Vector3(-2.6, 1.4, -1.0),
	Vector3(2.6, 1.4, -5.2),
]

@onready var hud: CanvasLayer = $GameHud
@onready var orbs_root: Node3D = $OrbsRoot
@onready var player: CharacterBody3D = $Player

var _orbs: Array[Area3D] = []
var _orb_mats: Array[StandardMaterial3D] = []
var _traps: Array[Area3D] = []
var _order: Array[int] = [0, 1, 2, 3, 4]
var _step_in_cycle: int = 0
var _cycle_num: int = 1
var _score: int = 0
var _combo: int = 0
var _best_combo: int = 0
var _time_accum: float = 0.0
var _time_left: float = 60.0
var _orb_time_left: float = 8.0
var _last_shown_sec: int = -1
var _last_wrong_msec: int = 0
var _last_trap_msec: int = 0
var _game_over: bool = false
var _golden_orb: Area3D = null


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _is_match_authority() -> bool:
	if NakamaManager.current_match_id.is_empty() or NakamaManager.session == null:
		return true
	var ids := NakamaManager.players_in_match.keys()
	ids.sort()
	return ids.is_empty() or str(ids[0]) == NakamaManager.session.user_id


func _ready() -> void:
	randomize()
	_score = 0
	MissionManager.session_score = 0
	hud.set_score(0)
	CelestialArenaBackdrop.attach_to(self)
	if not NakamaManager.expedition_event_received.is_connected(_on_net_event):
		NakamaManager.expedition_event_received.connect(_on_net_event)
	_spawn_orbs()
	_spawn_traps()
	_reset_orb_timer()
	_highlight_next()


func _current_target_idx() -> int:
	return _order[_step_in_cycle]


func _reset_orb_timer() -> void:
	_orb_time_left = maxf(4.2, 8.5 - float(_cycle_num - 1) * 0.7)


func _on_net_event(data: Dictionary) -> void:
	var ev: String = str(data.get("event", ""))
	if ev == "orb_hit":
		var idx: int = int(str(data.get("id", "-1")))
		if not _game_over and idx == _current_target_idx():
			_advance_orb(idx, false)
	elif ev == "orb_skip":
		var next_step: int = int(str(data.get("id", "-1")))
		if not _game_over and next_step >= 0 and next_step < _order.size():
			_combo = 0
			_step_in_cycle = next_step
			_reset_orb_timer()
			_highlight_next()
	elif ev == "orb_cycle":
		var parsed = JSON.parse_string(str(data.get("id", "")))
		if typeof(parsed) == TYPE_DICTIONARY:
			_cycle_num = int(parsed.get("cycle", _cycle_num))
			var raw_ord = parsed.get("order", [])
			if typeof(raw_ord) == TYPE_ARRAY and raw_ord.size() == 5:
				_order = [int(raw_ord[0]), int(raw_ord[1]), int(raw_ord[2]), int(raw_ord[3]), int(raw_ord[4])]
			_step_in_cycle = 0
			_reset_orb_timer()
			_highlight_next()


func _broadcast_cycle() -> void:
	if NakamaManager.current_match_id.is_empty():
		return
	var payload := JSON.stringify({"cycle": _cycle_num, "order": _order})
	NakamaManager.send_expedition_event("orb_cycle", payload)


func _spawn_orbs() -> void:
	for i in ORB_SPOTS.size():
		var area := Area3D.new()
		area.position = ORB_SPOTS[i]
		area.set_meta("base_pos", ORB_SPOTS[i])

		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.62
		sm.height = 1.24
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.32, 0.42, 0.58, 1.0)
		mat.roughness = 0.28
		sm.material = mat
		mi.mesh = sm
		mi.name = "OrbMesh"
		area.add_child(mi)

		var lbl := Label3D.new()
		lbl.text = str(i + 1)
		lbl.position = Vector3(0.0, 1.15, 0.0)
		lbl.font_size = 52
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.outline_size = 10
		area.add_child(lbl)

		var col := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 1.05
		col.shape = sp
		area.add_child(col)

		var idx := i
		area.body_entered.connect(func(body: Node3D) -> void:
			if _game_over or not (body is CharacterBody3D):
				return
			if idx == _current_target_idx():
				_advance_orb(idx, true)
				NakamaManager.send_expedition_event("orb_hit", str(idx))
			else:
				_handle_wrong_orb(idx)
		)
		orbs_root.add_child(area)
		_orbs.append(area)
		_orb_mats.append(mat)


func _spawn_traps() -> void:
	for i in TRAP_SPOTS.size():
		var area := Area3D.new()
		area.position = TRAP_SPOTS[i]
		area.set_meta("base_pos", TRAP_SPOTS[i])

		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.56
		sm.height = 1.12
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.92, 0.16, 0.22, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.96, 0.12, 0.18, 1.0)
		mat.emission_energy_multiplier = 1.3
		mat.roughness = 0.25
		sm.material = mat
		mi.mesh = sm
		area.add_child(mi)

		var lbl := Label3D.new()
		lbl.text = "☠ -3s / -25"
		lbl.position = Vector3(0.0, 1.0, 0.0)
		lbl.font_size = 38
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.modulate = Color(1.0, 0.45, 0.45, 1.0)
		lbl.outline_size = 8
		area.add_child(lbl)

		var col := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 0.85
		col.shape = sp
		area.add_child(col)

		area.body_entered.connect(func(body: Node3D) -> void:
			if _game_over or not (body is CharacterBody3D):
				return
			var now_msec: int = Time.get_ticks_msec()
			if now_msec - _last_trap_msec < 900:
				return
			_last_trap_msec = now_msec
			_combo = 0
			_score = maxi(_score - 25, 0)
			MissionManager.session_score = _score
			hud.set_score(_score)
			_time_left = maxf(_time_left - 3.0, 0.0)
			_play_sfx("alert")
			_pulse_orb(area)
			# Empuje suave hacia atrás
			var push_dir: Vector3 = (body.global_position - area.global_position)
			push_dir.y = 0.0
			if push_dir.length() > 0.05:
				body.velocity += push_dir.normalized() * 6.5
				body.velocity.y = 3.5
			hud.set_objective("¡Orbe trampa! -3s · -25 pts · Combo reiniciado")
		)
		orbs_root.add_child(area)
		_traps.append(area)


func _spawn_golden_orb() -> void:
	if is_instance_valid(_golden_orb):
		_golden_orb.queue_free()
		_golden_orb = null

	var spot := Vector3(randf_range(-5.5, 5.5), 1.7, randf_range(-6.5, 3.0))
	var area := Area3D.new()
	area.position = spot
	area.set_meta("base_y", spot.y)

	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.46
	sm.height = 0.92
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.88, 0.22, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.78, 0.14, 1.0)
	mat.emission_energy_multiplier = 2.4
	mat.metallic = 0.85
	mat.roughness = 0.18
	sm.material = mat
	mi.mesh = sm
	area.add_child(mi)

	var lbl := Label3D.new()
	lbl.text = "★ +5s"
	lbl.position = Vector3(0.0, 0.85, 0.0)
	lbl.font_size = 42
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.outline_size = 8
	area.add_child(lbl)

	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.95
	col.shape = sp
	area.add_child(col)

	area.body_entered.connect(func(body: Node3D) -> void:
		if _game_over or not (body is CharacterBody3D) or not is_instance_valid(area):
			return
		area.set_deferred("monitoring", false)
		area.queue_free()
		_golden_orb = null
		_time_left += 5.0
		_score += 20
		MissionManager.session_score = _score
		GameState.add_rewards(6, 5)
		if body.has_method("apply_speed_boost"):
			body.apply_speed_boost(1.38, 2.8)
		_play_sfx("victory")
		hud.set_score(_score)
		hud.set_objective("¡Orbe Dorado! +5s · +20 pts y Turbo")
	)
	orbs_root.add_child(area)
	_golden_orb = area

	# Desaparece si no lo atrapas en 5.5s
	get_tree().create_timer(5.5).timeout.connect(func() -> void:
		if is_instance_valid(self) and is_inside_tree() and not _game_over and is_instance_valid(area) and _golden_orb == area:
			area.queue_free()
			_golden_orb = null
	)


func _handle_wrong_orb(idx: int) -> void:
	var now_msec: int = Time.get_ticks_msec()
	if now_msec - _last_wrong_msec < 800:
		return
	_last_wrong_msec = now_msec
	_combo = 0
	_score = maxi(_score - 15, 0)
	MissionManager.session_score = _score
	hud.set_score(_score)
	_time_left = maxf(_time_left - 2.0, 0.0)
	_play_sfx("alert")
	_pulse_orb(_orbs[idx])
	var mat := _orb_mats[idx]
	mat.albedo_color = Color(0.96, 0.22, 0.24, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.96, 0.16, 0.18, 1.0)
	hud.set_objective("¡Orden incorrecto! -2s · -15 pts · Toca #%d" % (_current_target_idx() + 1))
	get_tree().create_timer(0.45).timeout.connect(func() -> void:
		if is_instance_valid(self) and is_inside_tree() and not _game_over:
			_highlight_next()
	)


func _advance_orb(idx: int, is_local: bool) -> void:
	_combo += 1
	if _combo > _best_combo:
		_best_combo = _combo
	var cycle_done: bool = _step_in_cycle == _order.size() - 1

	if is_local:
		var pts: int = 15 if cycle_done else 10
		var coins: int = 5 if cycle_done else 2
		_score += pts
		MissionManager.session_score = _score
		GameState.add_rewards(4, coins)
		hud.set_score(_score)

	_play_sfx("victory" if cycle_done else "collect")
	_pulse_orb(_orbs[idx])

	if cycle_done:
		_cycle_num += 1
		_step_in_cycle = 0
		if _is_match_authority():
			_order.shuffle()
			_broadcast_cycle()
		_spawn_golden_orb()
	else:
		_step_in_cycle += 1

	_reset_orb_timer()
	_highlight_next()


func _pulse_orb(orb: Area3D) -> void:
	var tw := create_tween()
	tw.tween_property(orb, "scale", Vector3.ONE * 1.4, 0.12)
	tw.tween_property(orb, "scale", Vector3.ONE, 0.16)


func _highlight_next() -> void:
	var target_idx: int = _current_target_idx()
	for i in _orbs.size():
		var mat := _orb_mats[i]
		if i == target_idx:
			mat.albedo_color = Color(1.0, 0.78, 0.16, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.72, 0.14, 1.0)
			mat.emission_energy_multiplier = 1.9
		else:
			mat.albedo_color = Color(0.32, 0.42, 0.58, 1.0)
			mat.emission_enabled = false
	_update_hud_text()


func _update_hud_text() -> void:
	var shown_sec: int = ceili(maxf(_time_left, 0.0))
	var tag: String = "  ·  ¡Móvil!" if _cycle_num >= 2 else ""
	hud.set_objective("Ciclo %d · Toca #%d (%ds) · Combo: %d · %ds%s" % [
		_cycle_num,
		_current_target_idx() + 1,
		ceili(maxf(_orb_time_left, 0.0)),
		_combo,
		shown_sec,
		tag,
	])


func _process(delta: float) -> void:
	if _game_over:
		return

	_time_accum += delta
	var move_amp: float = 0.0 if _cycle_num < 2 else minf(0.9 + float(_cycle_num - 2) * 0.35, 2.2)
	var move_spd: float = 1.2 + float(_cycle_num - 1) * 0.25

	for i in _orbs.size():
		var base: Vector3 = _orbs[i].get_meta("base_pos")
		_orbs[i].position.y = base.y + sin(_time_accum * 2.2 + float(i)) * 0.42
		if move_amp > 0.0:
			_orbs[i].position.x = base.x + sin(_time_accum * move_spd + float(i) * 1.4) * move_amp

	var trap_spd: float = 1.1 + float(_cycle_num - 1) * 0.28
	for i in _traps.size():
		var tbase: Vector3 = _traps[i].get_meta("base_pos")
		_traps[i].position.x = tbase.x + sin(_time_accum * trap_spd + float(i) * 2.5) * 2.8
		_traps[i].position.y = tbase.y + cos(_time_accum * 2.5 + float(i)) * 0.25

	if is_instance_valid(_golden_orb):
		var gy: float = float(_golden_orb.get_meta("base_y"))
		_golden_orb.position.y = gy + sin(_time_accum * 4.0) * 0.25
		_golden_orb.rotate_y(delta * 3.0)

	_orb_time_left -= delta
	if _orb_time_left <= 0.0:
		if _is_match_authority():
			_combo = 0
			_play_sfx("alert")
			_reset_orb_timer()
			_step_in_cycle = (_step_in_cycle + 1) % _order.size()
			NakamaManager.send_expedition_event("orb_skip", str(_step_in_cycle))
			_highlight_next()
		else:
			_orb_time_left = 0.25

	_time_left -= delta
	var shown_sec: int = maxi(int(ceil(_time_left)), 0)
	if shown_sec != _last_shown_sec:
		_last_shown_sec = shown_sec
		_update_hud_text()

	if _time_left <= 0.0:
		_finish_game()


func _finish_game() -> void:
	_game_over = true
	hud.timer_running = false
	if is_instance_valid(player):
		player.can_move = false
	var won: bool = _best_combo >= 8 or _cycle_num >= 3
	GameState.total_score += _score
	GameState.matches_played += 1
	if won:
		GameState.wins += 1
	GameState.record_match("ORBES MÁGICOS", won, _score)
	_play_sfx("victory" if won else "alert")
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
	title.text = "¡GRAN PARTIDA!" if won else "¡TIEMPO!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.16, 0.24, 0.40, 1.0))
	vbox.add_child(title)

	var details := Label.new()
	details.text = "Ciclos alcanzados: %d\nMejor combo: %d\nPuntos de sesión: %d pts" % [
		_cycle_num,
		_best_combo,
		MissionManager.session_score,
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


func _on_fall_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.global_position = Vector3(0, 1.0, 6.0)
		body.velocity = Vector3.ZERO


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
