extends Node3D
## Gestor de la Expedición Cooperativa en Islas Celestiales.

const TOTAL_CRYSTALS := 3

@onready var spawn_point: Marker3D = $SpawnPoint
@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $GameHud
@onready var sky_bridge: StaticBody3D = $SkyBridge
@onready var victory_panel: PanelContainer = $ExpeditionUI/VictoryPanel
@onready var victory_title: Label = $ExpeditionUI/VictoryPanel/Layout/TitleLabel
@onready var victory_details: Label = $ExpeditionUI/VictoryPanel/Layout/DetailsLabel

var _crystals_found: int = 0
var _bridge_active: bool = false
var _expedition_done: bool = false
var _team_points: int = 0
var _item_label: String = "Cristales"
var _win_heading: String = "¡EXPEDICIÓN COMPLETADA!"
var _require_bridge: bool = false


func _ready() -> void:
	victory_panel.visible = false
	sky_bridge.visible = false
	sky_bridge.process_mode = Node.PROCESS_MODE_DISABLED

	match MissionManager.current_mode:
		"CONSTRUYE_CONQUISTA":
			_item_label = "Materiales"
			_win_heading = "¡TEMPLO CONQUISTADO!"
			_require_bridge = true
		"MISION_RESCATE":
			_item_label = "Reliquias"
			_win_heading = "¡RESCATE COMPLETADO!"
		"CAZA_TESORO":
			_item_label = "Tesoros"
			_win_heading = "¡TESORO ENCONTRADO!"
		_:
			_item_label = "Cristales"
			_win_heading = "¡EXPEDICIÓN COMPLETADA!"

	hud.set_objective("Reúne 3 %s (0/3)" % _item_label)
	NakamaManager.expedition_event_received.connect(_on_expedition_event_received)


func _on_crystal_collected(_crystal_id: String) -> void:
	if _expedition_done:
		return
	_crystals_found += 1
	_team_points += GameState.SCORE_REWARDS["help_team"]
	hud.set_score(_team_points)

	if _crystals_found < TOTAL_CRYSTALS:
		hud.set_objective("%s: %d/%d — Activa el pedestal o sube al Templo" % [_item_label, _crystals_found, TOTAL_CRYSTALS])
	else:
		hud.set_objective("¡3/3 %s! Llega a la Reliquia del Templo Dorado" % _item_label)


func _on_bridge_pedestal_body_entered(body: Node3D) -> void:
	if body == player and not _bridge_active:
		hud.set_objective("Presiona [E] / USAR para activar el Puente Celestial")
		if body.has_method("set_interactable"):
			body.set_interactable(self)


func _on_bridge_pedestal_body_exited(body: Node3D) -> void:
	if body == player and body.has_method("clear_interactable"):
		body.clear_interactable(self)


func interact() -> void:
	if _bridge_active:
		return
	_activate_sky_bridge()
	NakamaManager.send_expedition_event("bridge", "main")


func _activate_sky_bridge() -> void:
	_bridge_active = true
	sky_bridge.visible = true
	sky_bridge.process_mode = Node.PROCESS_MODE_INHERIT
	_team_points += GameState.SCORE_REWARDS["help_team"]
	hud.set_score(_team_points)
	hud.set_objective("¡Puente Celestial activado! Sube al Templo Dorado")


func _on_temple_relic_body_entered(body: Node3D) -> void:
	if body != player or _expedition_done:
		return
	if _crystals_found < TOTAL_CRYSTALS:
		hud.set_objective("Faltan %s (%d/%d) antes de tomar la Reliquia" % [_item_label.to_lower(), _crystals_found, TOTAL_CRYSTALS])
		return
	if _require_bridge and not _bridge_active:
		hud.set_objective("Primero construye el Puente Celestial con [E] en el pedestal")
		return

	_complete_expedition()


func _complete_expedition() -> void:
	_expedition_done = true
	AudioManager.play_sfx("victory")
	player.can_move = false
	if player.has_method("play_celebrate"):
		player.play_celebrate()
	hud.timer_running = false

	var win_pts: int = GameState.SCORE_REWARDS["minigame_win"]
	_team_points += win_pts
	hud.set_score(_team_points)
	hud.set_objective(_win_heading)

	GameState.total_score += _team_points
	GameState.wins += 1
	GameState.matches_played += 1
	GameState.add_rewards(120, 60)
	GameState.record_match(MissionManager.get_mode_title(), true, _team_points)

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	victory_title.text = _win_heading
	victory_details.text = "Modo: %s\nTiempo: %.1f s\nPuntos de equipo: +%d\nRecompensa: +120 XP  ·  +60 Monedas" % [
		MissionManager.get_mode_title(),
		hud.elapsed_seconds,
		_team_points,
	]
	victory_panel.visible = true


func _on_expedition_event_received(data: Dictionary) -> void:
	var ev_name: String = str(data.get("event", ""))
	var item_id: String = str(data.get("id", ""))
	if ev_name == "crystal":
		var node := get_node_or_null("Crystals/" + item_id)
		if node and node.has_method("mark_collected") and node.mark_collected():
			_on_crystal_collected(item_id)
	elif ev_name == "bridge" and not _bridge_active:
		_activate_sky_bridge()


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
