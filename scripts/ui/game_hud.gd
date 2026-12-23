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

	_sync_pause_audio_ui()
	var current_scene := get_tree().current_scene
	if current_scene and current_scene.scene_file_path.ends_with("nexus_arena.tscn"):
		hub_button.visible = false


func _process(delta: float) -> void:
	if not timer_running:
		return
	elapsed_seconds += delta
	var mins: int = int(elapsed_seconds) / 60
	var secs: int = int(elapsed_seconds) % 60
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
