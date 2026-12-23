extends Control
## Sala de Espera mejorada: emparejamiento automático, código privado, listo/no listo y equipos flexibles.

@onready var adventure_summary: Label = $CenterContainer/Panel/Layout/SummaryLabel
@onready var room_code_label: Label = $CenterContainer/Panel/Layout/RoomInfoRow/RoomCodeLabel
@onready var join_code_input: LineEdit = $CenterContainer/Panel/Layout/JoinRow/JoinCodeInput
@onready var players_list: ItemList = $CenterContainer/Panel/Layout/PlayersList
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel
@onready var search_button: Button = $CenterContainer/Panel/Layout/MatchmakingRow/SearchButton
@onready var cancel_search_button: Button = $CenterContainer/Panel/Layout/MatchmakingRow/CancelSearchButton
@onready var ready_button: Button = $CenterContainer/Panel/Layout/MatchActions/ReadyButton
@onready var start_button: Button = $CenterContainer/Panel/Layout/MatchActions/StartButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	adventure_summary.text = "%s  ·  Equipo de %d  ·  Rol: %s" % [
		MissionManager.get_mode_title(),
		MissionManager.selected_team_size,
		MissionManager.selected_role,
	]
	cancel_search_button.disabled = true

	NakamaManager.match_joined.connect(_on_match_joined)
	NakamaManager.match_error.connect(_on_match_error)
	NakamaManager.players_updated.connect(_on_players_updated)
	NakamaManager.match_started.connect(_on_match_started)
	NakamaManager.matchmaking_status.connect(_on_matchmaking_status)
	_refresh_room_ui()
	_on_players_updated(NakamaManager.players_in_match)


func _refresh_room_ui() -> void:
	var has_room: bool = not NakamaManager.current_match_id.is_empty()
	room_code_label.text = "Código de sala: %s" % (NakamaManager.current_match_id if has_room else "Ninguna")
	start_button.disabled = not has_room
	ready_button.disabled = not has_room
	ready_button.text = "NO LISTO" if NakamaManager.my_ready else "LISTO"


func _on_search_button_pressed() -> void:
	await NakamaManager.start_matchmaking()


func _on_cancel_search_button_pressed() -> void:
	await NakamaManager.cancel_matchmaking()


func _on_create_room_button_pressed() -> void:
	status_label.text = "Creando sala privada..."
	await NakamaManager.create_room()


func _on_join_room_button_pressed() -> void:
	status_label.text = "Uniéndose a sala..."
	await NakamaManager.join_room(join_code_input.text)


func _on_copy_code_button_pressed() -> void:
	if not NakamaManager.current_match_id.is_empty():
		DisplayServer.clipboard_set(NakamaManager.current_match_id)
		status_label.text = "Código copiado para invitar amigos."


func _on_team_button_pressed() -> void:
	NakamaManager.toggle_my_team()


func _on_ready_button_pressed() -> void:
	NakamaManager.toggle_my_ready()
	_refresh_room_ui()


func _on_start_button_pressed() -> void:
	await NakamaManager.start_online_match("res://scenes/environments/nexus_arena.tscn")


func _on_leave_button_pressed() -> void:
	await NakamaManager.cancel_matchmaking()
	await NakamaManager.leave_room()
	_refresh_room_ui()
	status_label.text = "Saliste de la sala."


func _on_back_button_pressed() -> void:
	await NakamaManager.cancel_matchmaking()
	await NakamaManager.leave_room()
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")


func _on_match_joined(_match_id: String) -> void:
	status_label.text = "Conectado a la sala."
	_refresh_room_ui()


func _on_match_error(reason: String) -> void:
	status_label.text = reason


func _on_matchmaking_status(searching: bool, message: String) -> void:
	search_button.disabled = searching
	cancel_search_button.disabled = not searching
	status_label.text = message


func _on_players_updated(players: Dictionary) -> void:
	players_list.clear()
	var target_slots: int = MissionManager.selected_team_size
	if MissionManager.selected_match_format == "VERSUS":
		target_slots *= 2

	for user_id in players:
		var info: Dictionary = players[user_id]
		var team_name: String = "Equipo Sol" if int(info.get("team", 0)) == 0 else "Equipo Brisa"
		var ready_txt: String = "LISTO" if bool(info.get("ready", false)) else "Esperando"
		var role_txt: String = str(info.get("role", "Libre"))
		players_list.add_item("%s  ·  %s  ·  %s  ·  [%s]" % [
			info.get("username", "Aventurero"),
			team_name,
			role_txt,
			ready_txt,
		])

	var empty_slots: int = maxi(target_slots - players.size(), 0)
	for _i in range(empty_slots):
		players_list.add_item("— Espacio disponible —")


func _on_match_started(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
