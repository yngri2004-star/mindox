extends CanvasLayer
## HUD minimalista de partida: objetivo, tiempo, puntuación de equipo, compañeros y misión.

@onready var timer_label: Label = $MarginContainer/VBox/TopPanel/TopBar/TimerLabel
@onready var score_label: Label = $MarginContainer/VBox/TopPanel/TopBar/ScoreLabel
@onready var team_label: Label = $MarginContainer/VBox/TopPanel/TopBar/TeamLabel
@onready var objective_label: Label = $MarginContainer/VBox/TopPanel/TopBar/ObjectiveLabel
@onready var mission_label: Label = $MarginContainer/VBox/MissionPill/MissionLabel
@onready var pause_overlay: Control = $PauseOverlay
@onready var touch_controls: Node = get_node_or_null("TouchControls")
@onready var hub_button: Button = $PauseOverlay/CenterContainer/PauseCard/VBox/HubButton
@onready var mute_button: Button = $PauseOverlay/CenterContainer/PauseCard/VBox/MuteButton
@onready var music_slider: HSlider = $PauseOverlay/CenterContainer/PauseCard/VBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $PauseOverlay/CenterContainer/PauseCard/VBox/SfxRow/SfxSlider

var elapsed_seconds: float = 0.0
var current_score: int = 0
var timer_running: bool = true
var _saved_master_vol: float = 0.8
var _touch_was_visible: bool = false
var _last_timer_sec: int = -1
var _chat_toggle_btn: Button = null
var _chat_panel: PanelContainer = null
var _chat_messages_box: VBoxContainer = null
var _chat_scroll: ScrollContainer = null
var _chat_input: LineEdit = null
var _vote_panel: PanelContainer = null
var _vote_label: Label = null
var _proposed_scene: String = ""
var _last_vote_msec: int = 0


func _ready() -> void:
	if MissionManager.current_mission.is_empty():
		MissionManager.start_mode(MissionManager.current_mode)

	set_score(MissionManager.session_score)
	set_objective(MissionManager.get_mode_title())
	mission_label.text = "Misión: %s" % MissionManager.get_mission_hud_text()
	_refresh_team_count()

	MissionManager.mission_updated.connect(_on_mission_updated)
	MissionManager.clue_found.connect(_on_clue_found)
	MissionManager.mission_completed.connect(_on_mission_completed)
	NakamaManager.players_updated.connect(_on_players_updated)
	NakamaManager.chat_message_received.connect(_on_chat_message_received)
	NakamaManager.minigame_vote_received.connect(_on_minigame_vote_received)
	NakamaManager.match_started.connect(_on_net_match_started)

	_build_online_chat_ui()
	_build_vote_banner_ui()
	_refresh_online_ui_visibility()

	_sync_pause_audio_ui()
	var current_scene := get_tree().current_scene
	if current_scene and current_scene.scene_file_path.ends_with("nexus_arena.tscn"):
		hub_button.visible = false


func _process(delta: float) -> void:
	if not timer_running:
		return
	elapsed_seconds += delta
	var total_sec: int = int(elapsed_seconds)
	if total_sec != _last_timer_sec:
		_last_timer_sec = total_sec
		var mins: int = total_sec / 60
		var secs: int = total_sec % 60
		timer_label.text = "%02d:%02d" % [mins, secs]


func set_score(new_score: int) -> void:
	current_score = new_score
	score_label.text = "Equipo: %d pts" % current_score


func set_objective(text: String) -> void:
	objective_label.text = text


func _refresh_team_count() -> void:
	var count: int = maxi(NakamaManager.players_in_match.size(), 1)
	team_label.text = "Equipo: %d" % count


func _on_players_updated(_players: Dictionary) -> void:
	_refresh_team_count()
	_refresh_online_ui_visibility()


func _refresh_online_ui_visibility() -> void:
	var online: bool = not NakamaManager.current_match_id.is_empty()
	if is_instance_valid(_chat_toggle_btn):
		_chat_toggle_btn.visible = online
	if not online and is_instance_valid(_chat_panel):
		_chat_panel.visible = false


func _build_online_chat_ui() -> void:
	# Botón compacto 💬 arriba a la derecha (debajo de ☰), libre de joystick y botones táctiles.
	_chat_toggle_btn = Button.new()
	_chat_toggle_btn.text = "💬"
	_chat_toggle_btn.tooltip_text = "Chat en vivo (se borra al salir)"
	_chat_toggle_btn.anchor_left = 1.0
	_chat_toggle_btn.anchor_right = 1.0
	_chat_toggle_btn.anchor_top = 0.0
	_chat_toggle_btn.anchor_bottom = 0.0
	_chat_toggle_btn.offset_left = -64.0
	_chat_toggle_btn.offset_right = -16.0
	_chat_toggle_btn.offset_top = 104.0
	_chat_toggle_btn.offset_bottom = 148.0
	_chat_toggle_btn.pressed.connect(func() -> void:
		if is_instance_valid(_chat_panel):
			_chat_panel.visible = not _chat_panel.visible
			if _chat_panel.visible:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_chat_input.grab_focus()
	)
	add_child(_chat_toggle_btn)

	# Panel compacto efímero arriba a la derecha debajo del botón 💬 (no tapa joystick ni USAR/SALTAR).
	_chat_panel = PanelContainer.new()
	_chat_panel.visible = false
	_chat_panel.anchor_left = 1.0
	_chat_panel.anchor_right = 1.0
	_chat_panel.anchor_top = 0.0
	_chat_panel.anchor_bottom = 0.0
	_chat_panel.offset_left = -336.0
	_chat_panel.offset_right = -16.0
	_chat_panel.offset_top = 156.0
	_chat_panel.offset_bottom = 356.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.10, 0.18, 0.86)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.86, 0.72, 0.36, 0.85)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_right = 12
	style.corner_radius_bottom_left = 12
	style.content_margin_left = 10
	style.content_margin_top = 8
	style.content_margin_right = 10
	style.content_margin_bottom = 8
	_chat_panel.add_theme_stylebox_override("panel", style)
	add_child(_chat_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_chat_panel.add_child(vbox)

	var header := Label.new()
	header.text = "Chat de sala (temporal)"
	header.add_theme_font_size_override("font_size", 13)
	header.add_theme_color_override("font_color", Color(0.95, 0.84, 0.50, 1.0))
	vbox.add_child(header)

	_chat_scroll = ScrollContainer.new()
	_chat_scroll.custom_minimum_size = Vector2(280, 120)
	_chat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_chat_scroll)

	_chat_messages_box = VBoxContainer.new()
	_chat_messages_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_messages_box.add_theme_constant_override("separation", 3)
	_chat_scroll.add_child(_chat_messages_box)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vbox.add_child(row)

	_chat_input = LineEdit.new()
	_chat_input.placeholder_text = "Escribe un mensaje..."
	_chat_input.max_length = 140
	_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_input.text_submitted.connect(func(txt: String) -> void:
		if NakamaManager.send_chat_message(txt):
			_chat_input.clear()
	)
	row.add_child(_chat_input)

	var send_btn := Button.new()
	send_btn.text = "Enviar"
	send_btn.pressed.connect(func() -> void:
		if NakamaManager.send_chat_message(_chat_input.text):
			_chat_input.clear()
	)
	row.add_child(send_btn)

	for entry in NakamaManager.chat_history:
		_on_chat_message_received(str(entry.get("name", "")), str(entry.get("msg", "")))


func _on_chat_message_received(sender_name: String, message: String) -> void:
	if not is_instance_valid(_chat_messages_box):
		return
	var lbl := Label.new()
	lbl.text = "%s: %s" % [sender_name, message]
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98, 1.0))
	_chat_messages_box.add_child(lbl)
	if _chat_messages_box.get_child_count() > NakamaManager.MAX_CHAT_HISTORY:
		_chat_messages_box.get_child(0).queue_free()
	await get_tree().process_frame
	if is_instance_valid(_chat_scroll):
		_chat_scroll.scroll_vertical = int(_chat_scroll.get_v_scroll_bar().max_value)


func _build_vote_banner_ui() -> void:
	_vote_panel = PanelContainer.new()
	_vote_panel.visible = false
	_vote_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_vote_panel.position = Vector2(-210, 108)
	_vote_panel.custom_minimum_size = Vector2(420, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.98, 0.95, 0.86, 0.96)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 3
	style.border_color = Color(0.84, 0.64, 0.22, 1.0)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_right = 12
	style.corner_radius_bottom_left = 12
	style.content_margin_left = 14
	style.content_margin_top = 8
	style.content_margin_right = 14
	style.content_margin_bottom = 8
	_vote_panel.add_theme_stylebox_override("panel", style)
	add_child(_vote_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	_vote_panel.add_child(hbox)

	_vote_label = Label.new()
	_vote_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vote_label.add_theme_color_override("font_color", Color(0.18, 0.14, 0.10, 1.0))
	hbox.add_child(_vote_label)

	var join_btn := Button.new()
	join_btn.text = "Entrar juntos"
	join_btn.pressed.connect(func() -> void:
		if not _proposed_scene.is_empty():
			_vote_panel.visible = false
			await NakamaManager.start_online_match(_proposed_scene)
	)
	hbox.add_child(join_btn)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.pressed.connect(func() -> void:
		_vote_panel.visible = false
	)
	hbox.add_child(close_btn)


func _on_minigame_vote_received(scene_path: String, title: String, proposer: String) -> void:
	if not is_instance_valid(_vote_panel):
		return
	var now_msec: int = Time.get_ticks_msec()
	if now_msec - _last_vote_msec < 1200 and scene_path == _proposed_scene:
		return
	_last_vote_msec = now_msec
	_proposed_scene = scene_path
	_vote_label.text = "%s propuso jugar: %s" % [proposer, title]
	_vote_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_net_match_started(scene_path: String) -> void:
	if is_inside_tree() and not scene_path.is_empty():
		get_tree().paused = false
		get_tree().change_scene_to_file(scene_path)


func _on_mission_updated(text: String) -> void:
	mission_label.text = "Misión: %s" % text
	set_score(MissionManager.session_score)


func _on_clue_found(clue_text: String, points: int) -> void:
	set_score(MissionManager.session_score)
	set_objective("%s (+%d pts)" % [clue_text, points])


func _on_mission_completed(title: String, points: int) -> void:
	set_score(MissionManager.session_score)
	set_objective("¡Misión completada: %s! (+%d pts)" % [title, points])


func _on_menu_button_pressed() -> void:
	if pause_overlay.visible:
		_close_pause()
	else:
		_open_pause()


func _open_pause() -> void:
	_sync_pause_audio_ui()
	if touch_controls and touch_controls is CanvasItem:
		_touch_was_visible = (touch_controls as CanvasItem).visible
		(touch_controls as CanvasItem).visible = false
	pause_overlay.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true


func _close_pause() -> void:
	pause_overlay.visible = false
	if touch_controls and touch_controls is CanvasItem:
		(touch_controls as CanvasItem).visible = _touch_was_visible
	get_tree().paused = false


func _exit_tree() -> void:
	if get_tree() and get_tree().paused:
		get_tree().paused = false


func _on_resume_pressed() -> void:
	_close_pause()


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_hub_pressed() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")


func _sync_pause_audio_ui() -> void:
	if GameState.master_volume > 0.01:
		_saved_master_vol = GameState.master_volume
		mute_button.text = "🔊  Sonido: ACTIVADO"
	else:
		mute_button.text = "🔇  Sonido: SILENCIADO"
	music_slider.set_value_no_signal(GameState.music_volume)
	sfx_slider.set_value_no_signal(GameState.sfx_volume)


func _apply_audio_volumes() -> void:
	GameState.apply_audio_settings()
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("apply_volumes"):
		am.apply_volumes()


func _on_mute_pressed() -> void:
	if GameState.master_volume > 0.01:
		_saved_master_vol = GameState.master_volume
		GameState.master_volume = 0.0
	else:
		GameState.master_volume = maxf(_saved_master_vol, 0.8)
	_apply_audio_volumes()
	GameState.save_data()
	_sync_pause_audio_ui()


func _on_music_slider_changed(val: float) -> void:
	GameState.music_volume = val
	_apply_audio_volumes()
	GameState.save_data()


func _on_sfx_slider_changed(val: float) -> void:
	GameState.sfx_volume = val
	_apply_audio_volumes()
	GameState.save_data()
