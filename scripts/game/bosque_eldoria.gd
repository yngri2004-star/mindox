extends Node3D
## Mundo de aventura: Bosque de Eldoria (bosque encantado, río, gruta y rescate).

const TOTAL_RELICS := 3

@onready var spawn_point: Marker3D = $SpawnPoint
@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $GameHud
@onready var victory_panel: PanelContainer = $EldoriaUI/VictoryPanel
@onready var victory_title: Label = $EldoriaUI/VictoryPanel/Layout/TitleLabel
@onready var victory_details: Label = $EldoriaUI/VictoryPanel/Layout/DetailsLabel

var _relics_found: int = 0
var _team_points: int = 0
var _done: bool = false


func _ready() -> void:
	victory_panel.visible = false
	hud.set_objective("Bosque de Eldoria: Encuentra 3 Reliquias (0/3)")
	NakamaManager.expedition_event_received.connect(_on_expedition_event_received)


func _on_relic_collected(_relic_id: String) -> void:
	if _done:
		return
	_relics_found += 1
	_team_points += GameState.SCORE_REWARDS["help_team"]
	hud.set_score(_team_points)

	if _relics_found < TOTAL_RELICS:
		hud.set_objective("Reliquias encontradas: %d/%d — Explora el bosque" % [_relics_found, TOTAL_RELICS])
	else:
		hud.set_objective("¡3/3 Reliquias! Rescata al Guardián en la Gruta del Norte")


func _on_guardian_zone_body_entered(body: Node3D) -> void:
	if body != player or _done:
		return
	if _relics_found < TOTAL_RELICS:
		hud.set_objective("Necesitas 3 Reliquias (%d/%d) para liberar al Guardián" % [_relics_found, TOTAL_RELICS])
		return
	_complete_rescue()


func _complete_rescue() -> void:
	_done = true
	AudioManager.play_sfx("victory")
	player.can_move = false
	if player.has_method("play_celebrate"):
		player.play_celebrate()
	hud.timer_running = false

	var win_pts: int = GameState.SCORE_REWARDS["minigame_win"]
	_team_points += win_pts
	hud.set_score(_team_points)
	hud.set_objective("¡Rescate en Eldoria completado!")

	GameState.total_score += _team_points
	GameState.wins += 1
	GameState.matches_played += 1
	GameState.add_rewards(130, 65)
	GameState.record_match("%s (Eldoria)" % MissionManager.get_mode_title(), true, _team_points)

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	victory_title.text = "¡GUARDIÁN RESCATADO!"
	victory_details.text = "Tiempo: %.1f s\nPuntos de equipo: +%d\nRecompensa: +130 XP  ·  +65 Monedas" % [
		hud.elapsed_seconds,
		_team_points,
	]
	victory_panel.visible = true


func _on_expedition_event_received(data: Dictionary) -> void:
	if str(data.get("event", "")) == "crystal":
		var item_id: String = str(data.get("id", ""))
		var node := get_node_or_null("Relics/" + item_id)
		if node and node.has_method("mark_collected") and node.mark_collected():
			_on_relic_collected(item_id)


func _on_fall_safety_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.global_position = spawn_point.global_position
		body.velocity = Vector3.ZERO


func _on_retry_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_hub_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
