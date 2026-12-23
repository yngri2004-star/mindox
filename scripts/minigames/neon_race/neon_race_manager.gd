extends Node3D
## Gestor principal del minijuego NEON RACE.
## Controla la cuenta regresiva, puntos de control, trampas, meta y resultados.

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $GameHud
@onready var start_point: Marker3D = $StartPoint
@onready var countdown_label: Label = $RaceUI/CountdownLabel
@onready var result_panel: PanelContainer = $RaceUI/ResultPanel
@onready var result_details: Label = $RaceUI/ResultPanel/Layout/DetailsLabel

var _current_checkpoint: Vector3
var _race_started: bool = false
var _race_finished: bool = false
var _countdown: float = 3.0
var _best_time: float = 0.0


func _ready() -> void:
	_current_checkpoint = start_point.global_position
	result_panel.visible = false
	hud.timer_running = false
	hud.set_objective("Prepárate para NEON RACE")
	player.can_move = false
	countdown_label.visible = true


func _process(delta: float) -> void:
	if _race_finished or _race_started:
		return

	_countdown -= delta
	if _countdown > 0.0:
		countdown_label.text = str(int(ceil(_countdown)))
	else:
		_race_started = true
		countdown_label.text = "¡YA!"
		player.can_move = true
		hud.timer_running = true
		hud.set_objective("Llega a la meta neón")
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			if is_instance_valid(countdown_label):
				countdown_label.visible = false
		)


func _on_checkpoint_body_entered(body: Node3D, checkpoint_path: NodePath) -> void:
	if body == player and not _race_finished:
		var checkpoint_marker := get_node_or_null(checkpoint_path) as Marker3D
		if checkpoint_marker:
			_current_checkpoint = checkpoint_marker.global_position
			hud.set_objective("Punto de control alcanzado")


func _on_hazard_body_entered(body: Node3D) -> void:
	if body == player and not _race_finished:
		AudioManager.play_sfx("alert")
		player.global_position = _current_checkpoint
		player.velocity = Vector3.ZERO


func _on_finish_zone_body_entered(body: Node3D) -> void:
	if body != player or _race_finished:
		return

	_race_finished = true
	AudioManager.play_sfx("victory")
	player.can_move = false
	if player.has_method("play_celebrate"):
		player.play_celebrate()
	hud.timer_running = false

	var final_time: float = hud.elapsed_seconds
	var reward: int = GameState.SCORE_REWARDS["minigame_win"]
	MissionManager.session_score += reward
	hud.set_score(MissionManager.session_score)
	hud.set_objective("¡Carrera completada!")

	GameState.total_score += reward
	GameState.matches_played += 1
	GameState.wins += 1
	GameState.add_rewards(80, 40)
	GameState.record_match("CARRERA CELESTIAL", true, reward)

	if _best_time == 0.0 or final_time < _best_time:
		_best_time = final_time

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	result_details.text = "Tiempo: %.2f s\nRecompensa: +%d puntos\nTotal acumulado: %d pts" % [
		final_time,
		reward,
		GameState.total_score,
	]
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
