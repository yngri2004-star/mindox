extends Control
## DUELO SIMULTÁNEO DE RUNAS (Competitivo):
## Todos reciben el mismo patrón y pulsan a la vez con progreso en vivo (● ● ○).
## Un error aplica un shake de 0.8s y reinicia tu secuencia (no quedas eliminado).
## En solitario incluye un rival bot («Zorro Rival») para probar la carrera al instante.

const PAD_DATA := [
	{"name": "SOL", "symbol": "☀", "base": Color(0.85, 0.65, 0.2), "lit": Color(1.0, 0.9, 0.35)},
	{"name": "HOJA", "symbol": "✿", "base": Color(0.22, 0.6, 0.32), "lit": Color(0.45, 0.95, 0.55)},
	{"name": "AGUA", "symbol": "≈", "base": Color(0.2, 0.55, 0.85), "lit": Color(0.45, 0.85, 1.0)},
	{"name": "CRISTAL", "symbol": "◆", "base": Color(0.55, 0.35, 0.78), "lit": Color(0.85, 0.65, 1.0)},
]

const ROUND_OPTIONS := [3, 5, 7, 10]
const ROUND_TIME_LIMIT := 20.0
const STUN_DURATION := 0.8

@onready var main_panel: PanelContainer = $CenterContainer/Panel
@onready var top_menu_btn: Button = $TopMenuBtn
@onready var crystals_layer: Control = $CelestialCrystalsLayer
@onready var gems_row: HBoxContainer = $CenterContainer/Panel/Layout/GemsRow
@onready var pause_overlay: Control = $PauseOverlay
@onready var mute_btn: Button = $PauseOverlay/Center/PauseCard/VBox/MuteBtn
@onready var players_strip: VBoxContainer = $CenterContainer/Panel/Layout/PlayersStrip
@onready var round_label: Label = $CenterContainer/Panel/Layout/HeaderRow/RoundPill/RoundLabel
@onready var timer_label: Label = $CenterContainer/Panel/Layout/HeaderRow/TimerPill/TimerLabel
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel
@onready var pad_buttons: Array[Button] = [
	$CenterContainer/Panel/Layout/PadsGrid/Pad0,
	$CenterContainer/Panel/Layout/PadsGrid/Pad1,
	$CenterContainer/Panel/Layout/PadsGrid/Pad2,
	$CenterContainer/Panel/Layout/PadsGrid/Pad3,
]
@onready var result_panel: PanelContainer = $ResultOverlay/ResultPanel
@onready var result_title: Label = $ResultOverlay/ResultPanel/Layout/TitleLabel
@onready var result_details: Label = $ResultOverlay/ResultPanel/Layout/DetailsLabel

var _rng := RandomNumberGenerator.new()
var _sequence: Array[int] = []
var _player_index: int = 0
var _current_round: int = 0
var _accepting_input: bool = false
var _stunned: bool = false
var _time_left: float = ROUND_TIME_LIMIT
var _game_over: bool = false

# Estado competitivo: nombre, progreso, rondas ganadas
var _competitors: Dictionary = {} # id -> { "name": String, "prog": int, "wins": int, "is_me": bool, "is_bot": bool }
var _progress_labels: Dictionary = {} # id -> Label
var _is_online: bool = false
var _bot_timer: float = 1.6
var _speed_bonus_total: int = 0
var _my_rounds_won: int = 0
var _panel_base_pos: Vector2 = Vector2.ZERO
var _gem_labels: Array[Label] = []
var _floating_crystals: Array[Dictionary] = []
var _bg_time: float = 0.0
var _saved_master_vol: float = 0.8
var _total_rounds: int = 3
var _setup_overlay: Control = null


func _get_round_length(round_idx: int) -> int:
	return mini(3 + round_idx, 7)


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_rng.randomize()
	result_panel.visible = false
	_panel_base_pos = main_panel.position

	for i in range(pad_buttons.size()):
		var btn: Button = pad_buttons[i]
		btn.text = "%s\n%s" % [PAD_DATA[i]["symbol"], PAD_DATA[i]["name"]]
		btn.modulate = Color.WHITE
		btn.add_theme_stylebox_override("normal", _make_pad_style(PAD_DATA[i]["base"], false))
		btn.add_theme_stylebox_override("hover", _make_pad_style(PAD_DATA[i]["base"].lightened(0.14), false))
		btn.add_theme_stylebox_override("pressed", _make_pad_style(PAD_DATA[i]["lit"], true))
		btn.add_theme_stylebox_override("disabled", _make_pad_style(PAD_DATA[i]["base"].darkened(0.18), false))
		btn.pressed.connect(_on_pad_pressed.bind(i))

	_setup_celestial_crystals()
	_sync_mute_label()
	_setup_competitors()
	var nm := get_node_or_null("/root/NakamaManager")
	if nm and nm.has_signal("expedition_event_received"):
		nm.expedition_event_received.connect(_on_network_event)

	_show_rounds_selector()
	top_menu_btn.move_to_front()
	pause_overlay.move_to_front()


func _make_pad_style(col: Color, lit: bool) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = col
	st.border_width_left = 2
	st.border_width_top = 2
	st.border_width_right = 2
	st.border_width_bottom = 6 if not lit else 3
	st.border_color = col.lightened(0.45) if lit else col.darkened(0.32)
	st.set_corner_radius_all(16)
	st.shadow_color = col * Color(1, 1, 1, 0.55) if lit else Color(0, 0, 0, 0.35)
	st.shadow_size = 16 if lit else 6
	return st


func _setup_competitors() -> void:
	_competitors.clear()
	for ch in players_strip.get_children():
		ch.queue_free()
	_progress_labels.clear()

	var nm := get_node_or_null("/root/NakamaManager")
	var my_name: String = GameState.player_name if not GameState.player_name.is_empty() else "Tú"
	_is_online = (nm != null and not nm.current_match_id.is_empty() and nm.players_in_match.size() > 1)

	if _is_online:
		var my_id: String = nm.session.user_id if nm.session else "me"
		for uid in nm.players_in_match:
			var uname := str(nm.players_in_match[uid].get("username", "Aventurero"))
			_competitors[uid] = {"name": uname, "prog": 0, "wins": 0, "is_me": uid == my_id, "is_bot": false}
	else:
		_competitors["me"] = {"name": my_name, "prog": 0, "wins": 0, "is_me": true, "is_bot": false}
		_competitors["bot_fox"] = {"name": "Zorro Rival", "prog": 0, "wins": 0, "is_me": false, "is_bot": true}

	for cid in _competitors:
		var pill := PanelContainer.new()
		var pst := StyleBoxFlat.new()
		var is_me: bool = _competitors[cid]["is_me"]
		pst.bg_color = Color(0.15, 0.24, 0.42, 0.92) if is_me else Color(0.24, 0.16, 0.28, 0.92)
		pst.border_width_left = 1
		pst.border_width_top = 1
		pst.border_width_right = 1
		pst.border_width_bottom = 2
		pst.border_color = Color(0.32, 0.84, 0.98, 0.85) if is_me else Color(0.86, 0.54, 0.34, 0.78)
		pst.set_corner_radius_all(10)
		pst.content_margin_left = 12
		pst.content_margin_right = 12
		pst.content_margin_top = 6
		pst.content_margin_bottom = 6
		pill.add_theme_stylebox_override("panel", pst)

		var row := HBoxContainer.new()
		var nlbl := Label.new()
		nlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nlbl.add_theme_font_size_override("font_size", 15)
		nlbl.add_theme_color_override("font_color", Color(0.96, 0.95, 0.90) if is_me else Color(0.96, 0.84, 0.72))
		nlbl.text = ("★ " if is_me else "🦊 ") + str(_competitors[cid]["name"])
		var plbl := Label.new()
		plbl.add_theme_font_size_override("font_size", 18)
		plbl.add_theme_color_override("font_color", Color(0.32, 0.94, 0.82) if is_me else Color(0.98, 0.74, 0.32))
		row.add_child(nlbl)
		row.add_child(plbl)
		pill.add_child(row)
		players_strip.add_child(pill)
		_progress_labels[cid] = plbl

	_refresh_progress_strip()


func _show_rounds_selector() -> void:
	_set_pads_disabled(true)
	if _setup_overlay:
		_setup_overlay.visible = true
		return
	var ov := Control.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.07, 0.16, 0.68)
	ov.add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(440, 0)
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
	cc.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var title := Label.new()
	title.text = "✦  ELIGE LAS RONDAS  ✦"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.98, 0.86, 0.48))
	vb.add_child(title)

	var opt_row := HBoxContainer.new()
	opt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	opt_row.add_theme_constant_override("separation", 10)
	var opt_btns: Array[Button] = []
	for cnt in ROUND_OPTIONS:
		var b := Button.new()
		b.text = "%d" % cnt
		b.custom_minimum_size = Vector2(78, 48)
		b.add_theme_font_size_override("font_size", 20)
		b.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
		var sel_cnt: int = cnt
		b.pressed.connect(func() -> void:
			_total_rounds = sel_cnt
			_play_sfx("click")
			for ob in opt_btns:
				var is_sel: bool = (int(ob.text) == _total_rounds)
				ob.add_theme_stylebox_override("normal", _make_pad_style(Color(0.18, 0.54, 0.86) if is_sel else Color(0.20, 0.22, 0.34), is_sel))
		)
		var is_def: bool = (cnt == _total_rounds)
		b.add_theme_stylebox_override("normal", _make_pad_style(Color(0.18, 0.54, 0.86) if is_def else Color(0.20, 0.22, 0.34), is_def))
		opt_row.add_child(b)
		opt_btns.append(b)
	vb.add_child(opt_row)

	var start_btn := Button.new()
	start_btn.text = "✦  INICIAR DUELO  ✦"
	start_btn.custom_minimum_size = Vector2(0, 50)
	start_btn.add_theme_font_size_override("font_size", 19)
	start_btn.add_theme_color_override("font_color", Color(0.14, 0.10, 0.04))
	start_btn.add_theme_stylebox_override("normal", _make_pad_style(Color(0.95, 0.76, 0.24), true))
	start_btn.pressed.connect(func() -> void:
		_play_sfx("click")
		_setup_overlay.visible = false
		_my_rounds_won = 0
		_speed_bonus_total = 0
		_start_round(0)
	)
	vb.add_child(start_btn)

	add_child(ov)
	_setup_overlay = ov


func _refresh_progress_strip() -> void:
	var seq_len: int = _get_round_length(clampi(_current_round, 0, maxi(_total_rounds - 1, 0)))
	for cid in _competitors:
		var lbl := _progress_labels.get(cid) as Label
		if lbl == null:
			continue
		var prog: int = int(_competitors[cid]["prog"])
		var wins: int = int(_competitors[cid]["wins"])
		var dots := ""
		for i in seq_len:
			dots += "● " if i < prog else "○ "
		lbl.text = "%s (%d)" % [dots.strip_edges(), wins]


func _my_id() -> String:
	for cid in _competitors:
		if _competitors[cid]["is_me"]:
			return cid
	return "me"


func _setup_celestial_crystals() -> void:
	var colors := [
		Color(0.20, 0.78, 0.98, 0.24),
		Color(0.68, 0.36, 0.98, 0.22),
		Color(0.24, 0.92, 0.68, 0.20),
		Color(0.98, 0.78, 0.24, 0.18),
	]
	var spots := [
		Vector2(90, 120), Vector2(180, 480), Vector2(1100, 150), Vector2(1180, 510),
		Vector2(260, 220), Vector2(1020, 390), Vector2(120, 320), Vector2(1080, 270),
	]
	for i in spots.size():
		var poly := Polygon2D.new()
		var s := 22.0 + float(i % 3) * 14.0
		poly.polygon = PackedVector2Array([
			Vector2(0, -s * 1.4), Vector2(s * 0.68, 0),
			Vector2(0, s * 1.15), Vector2(-s * 0.68, 0)
		])
		poly.color = colors[i % colors.size()]
		poly.position = spots[i]
		crystals_layer.add_child(poly)
		_floating_crystals.append({"node": poly, "base_y": spots[i].y, "phase": float(i) * 0.9, "speed": 1.1 + float(i % 3) * 0.28})


func _build_progress_gems(count: int) -> void:
	for ch in gems_row.get_children():
		ch.queue_free()
	_gem_labels.clear()
	for i in count:
		var g := Label.new()
		g.text = "◆"
		g.add_theme_font_size_override("font_size", 28)
		g.add_theme_color_override("font_color", Color(0.55, 0.52, 0.46, 0.55))
		g.pivot_offset = Vector2(12, 16)
		gems_row.add_child(g)
		_gem_labels.append(g)


func _update_progress_gems(lit_count: int) -> void:
	for i in _gem_labels.size():
		var g := _gem_labels[i]
		if i < lit_count:
			g.add_theme_color_override("font_color", Color(0.18, 0.88, 0.98, 1.0))
			if i == lit_count - 1:
				g.scale = Vector2(1.45, 1.45)
				create_tween().tween_property(g, "scale", Vector2.ONE, 0.22)
		else:
			g.add_theme_color_override("font_color", Color(0.55, 0.52, 0.46, 0.55))


func _process(delta: float) -> void:
	_bg_time += delta
	for fc in _floating_crystals:
		var n := fc["node"] as Polygon2D
		n.position.y = float(fc["base_y"]) + sin(_bg_time * float(fc["speed"]) + float(fc["phase"])) * 16.0
		n.rotation = sin(_bg_time * 0.6 + float(fc["phase"])) * 0.14

	if _game_over or not _accepting_input or pause_overlay.visible:
		return

	_time_left -= delta
	timer_label.text = "⏱ %.1f s" % maxf(_time_left, 0.0)
	if _time_left <= 0.0:
		_finish_round_winner("", "¡Se acabó el tiempo de la ronda!")
		return

	# Simulación del rival bot cuando se juega en solitario
	if not _is_online and _competitors.has("bot_fox"):
		_bot_timer -= delta
		if _bot_timer <= 0.0:
			_bot_timer = _rng.randf_range(0.95, 1.55)
			if _rng.randf() < 0.80:
				_competitors["bot_fox"]["prog"] = int(_competitors["bot_fox"]["prog"]) + 1
				_refresh_progress_strip()
				if int(_competitors["bot_fox"]["prog"]) >= _sequence.size():
					_finish_round_winner("bot_fox", "¡Zorro Rival fue más rápido!")
			else:
				_competitors["bot_fox"]["prog"] = 0
				_refresh_progress_strip()


func _start_round(round_idx: int) -> void:
	_current_round = round_idx
	_player_index = 0
	_accepting_input = false
	_stunned = false
	_time_left = ROUND_TIME_LIMIT
	_bot_timer = _rng.randf_range(1.2, 1.8)

	for cid in _competitors:
		_competitors[cid]["prog"] = 0
	_refresh_progress_strip()

	round_label.text = "Ronda %d / %d" % [_current_round + 1, _total_rounds]
	timer_label.text = "⏱ %.1f s" % _time_left
	status_label.text = "Todos observan el patrón..."
	_set_pads_disabled(true)

	_sequence.clear()
	var seq_len: int = _get_round_length(_current_round)
	_build_progress_gems(seq_len)
	for _i in range(seq_len):
		_sequence.append(_rng.randi_range(0, PAD_DATA.size() - 1))

	_send_net_event("rune_seq", "%d:%s" % [_current_round, ",".join(_sequence.map(func(x): return str(x)))])

	await _play_sequence()
	if _game_over:
		return

	_accepting_input = true
	_set_pads_disabled(false)
	status_label.text = "¡YA! Pulsa antes que los demás (%d símbolos)" % seq_len


func _play_sequence() -> void:
	await get_tree().create_timer(0.55).timeout
	for pad_idx in _sequence:
		if _game_over or not is_inside_tree():
			return
		await _flash_pad(pad_idx, 0.38)
		if not is_inside_tree():
			return
		await get_tree().create_timer(0.16).timeout


func _flash_pad(pad_idx: int, duration: float) -> void:
	var btn: Button = pad_buttons[pad_idx]
	btn.add_theme_stylebox_override("normal", _make_pad_style(PAD_DATA[pad_idx]["lit"], true))
	btn.add_theme_stylebox_override("disabled", _make_pad_style(PAD_DATA[pad_idx]["lit"], true))
	await get_tree().create_timer(duration).timeout
	if is_instance_valid(btn):
		btn.add_theme_stylebox_override("normal", _make_pad_style(PAD_DATA[pad_idx]["base"], false))
		btn.add_theme_stylebox_override("disabled", _make_pad_style(PAD_DATA[pad_idx]["base"].darkened(0.18), false))


func _set_pads_disabled(disabled: bool) -> void:
	for btn in pad_buttons:
		btn.disabled = disabled


func _trigger_error_shake() -> void:
	_stunned = true
	_set_pads_disabled(true)
	_play_sfx("alert")
	status_label.text = "¡Ups! Reiniciando patrón (0.8s)..."
	var base_x := main_panel.position.x
	var tw := create_tween()
	tw.tween_property(main_panel, "position:x", base_x - 14.0, 0.06)
	tw.tween_property(main_panel, "position:x", base_x + 14.0, 0.06)
	tw.tween_property(main_panel, "position:x", base_x - 9.0, 0.06)
	tw.tween_property(main_panel, "position:x", base_x + 9.0, 0.06)
	tw.tween_property(main_panel, "position:x", base_x, 0.06)
	await get_tree().create_timer(STUN_DURATION).timeout
	if not is_inside_tree() or _game_over or not _accepting_input:
		return
	_stunned = false
	_set_pads_disabled(false)
	status_label.text = "¡Inténtalo de nuevo!"


func _on_pad_pressed(pad_idx: int) -> void:
	if not _accepting_input or _stunned or _game_over:
		return

	_flash_pad(pad_idx, 0.16)

	if pad_idx != _sequence[_player_index]:
		_player_index = 0
		var mid := _my_id()
		_competitors[mid]["prog"] = 0
		_update_progress_gems(0)
		_refresh_progress_strip()
		_send_net_event("rune_prog", "%s:0" % mid)
		_trigger_error_shake()
		return

	_player_index += 1
	var mid := _my_id()
	_competitors[mid]["prog"] = _player_index
	_update_progress_gems(_player_index)
	_refresh_progress_strip()
	_send_net_event("rune_prog", "%s:%d" % [mid, _player_index])
	_play_sfx("click")

	if _player_index >= _sequence.size():
		_send_net_event("rune_win", mid)
		_finish_round_winner(mid, "¡Terminaste primero! (+bonus velocidad)")


func _finish_round_winner(winner_id: String, msg: String) -> void:
	if not _accepting_input or _game_over:
		return
	_accepting_input = false
	_set_pads_disabled(true)

	if winner_id != "" and _competitors.has(winner_id):
		_competitors[winner_id]["wins"] = int(_competitors[winner_id]["wins"]) + 1
		if winner_id == _my_id():
			_my_rounds_won += 1
			var speed_bonus := int(roundf(_time_left * 3.0))
			_speed_bonus_total += speed_bonus
			GameState.add_rewards(20 + int(speed_bonus * 0.5), 15)
			_play_sfx("collect")
			status_label.text = "%s (+%d pts)" % [msg, speed_bonus]
		else:
			_play_sfx("alert")
			status_label.text = msg
	else:
		status_label.text = msg

	_refresh_progress_strip()
	await get_tree().create_timer(1.25).timeout
	if not is_inside_tree() or _game_over:
		return
	if _current_round + 1 < _total_rounds:
		_start_round(_current_round + 1)
	else:
		var needed_to_win := int(floor(float(_total_rounds) * 0.5)) + 1
		var won_match := _my_rounds_won >= needed_to_win
		_finish_match(won_match)


func _finish_match(won: bool) -> void:
	_game_over = true
	_accepting_input = false
	_set_pads_disabled(true)

	if won:
		_play_sfx("victory")
		var reward: int = GameState.SCORE_REWARDS["minigame_win"] + _speed_bonus_total
		MissionManager.session_score += reward
		GameState.total_score += reward
		GameState.wins += 1
		GameState.matches_played += 1
		GameState.add_rewards(70, 35)
		GameState.record_match("DUELO DE RUNAS", true, reward)
		result_title.text = "¡GANASTE EL DUELO!"
		result_details.text = "Rondas ganadas: %d / %d\nBonus velocidad: +%d pts\nTotal: +%d pts" % [
			_my_rounds_won, _total_rounds, _speed_bonus_total, reward
		]
	else:
		_play_sfx("alert")
		GameState.matches_played += 1
		GameState.record_match("DUELO DE RUNAS", false, _speed_bonus_total)
		result_title.text = "DUELO FINALIZADO"
		result_details.text = "Rondas ganadas: %d / %d\n¡Buen intento! Vuelve a retar al rival." % [
			_my_rounds_won, _total_rounds
		]

	result_panel.visible = true


func _send_net_event(ev_name: String, payload: String) -> void:
	if not _is_online:
		return
	var nm := get_node_or_null("/root/NakamaManager")
	if nm and nm.has_method("send_expedition_event"):
		nm.send_expedition_event(ev_name, payload)


func _on_network_event(ev: Dictionary) -> void:
	var ev_name := str(ev.get("event", ""))
	var val := str(ev.get("id", ""))
	if ev_name == "rune_prog":
		var parts := val.split(":")
		if parts.size() == 2 and _competitors.has(parts[0]) and parts[0] != _my_id():
			_competitors[parts[0]]["prog"] = int(parts[1])
			_refresh_progress_strip()
	elif ev_name == "rune_win" and _competitors.has(val) and val != _my_id():
		_finish_round_winner(val, "¡%s terminó primero!" % str(_competitors[val]["name"]))
	elif ev_name == "rune_seq" and not _accepting_input:
		var parts := val.split(":")
		if parts.size() == 2:
			_sequence.clear()
			for tok in parts[1].split(","):
				_sequence.append(int(tok))


func _on_pause_toggle() -> void:
	pause_overlay.move_to_front()
	pause_overlay.visible = not pause_overlay.visible
	_sync_mute_label()


func _sync_mute_label() -> void:
	if GameState.master_volume > 0.01:
		_saved_master_vol = GameState.master_volume
		mute_btn.text = "🔊  Sonido: ACTIVADO"
	else:
		mute_btn.text = "🔇  Sonido: SILENCIADO"


func _on_mute_toggle() -> void:
	if GameState.master_volume > 0.01:
		_saved_master_vol = GameState.master_volume
		GameState.master_volume = 0.0
	else:
		GameState.master_volume = maxf(_saved_master_vol, 0.8)
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("apply_volumes"):
		am.apply_volumes()
	GameState.save_data()
	_sync_mute_label()


func _on_retry_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_arena_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
