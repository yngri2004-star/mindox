extends Control
## Sala multijugador: crear sala, unirse por código, ver jugadores y elegir equipo.

@onready var room_code_label: Label = $CenterContainer/Panel/Layout/RoomInfoRow/RoomCodeLabel
@onready var join_code_input: LineEdit = $CenterContainer/Panel/Layout/JoinRow/JoinCodeInput
@onready var players_list: ItemList = $CenterContainer/Panel/Layout/PlayersList
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel
@onready var start_button: Button = $CenterContainer/Panel/Layout/MatchActions/StartButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	NakamaManager.match_joined.connect(_on_match_joined)
	NakamaManager.match_error.connect(_on_match_error)
	NakamaManager.players_updated.connect(_on_players_updated)
	NakamaManager.match_started.connect(_on_match_started)
	_refresh_room_ui()


func _refresh_room_ui() -> void:
	var has_room: bool = not NakamaManager.current_match_id.is_empty()
	room_code_label.text = "Código de sala: %s" % (NakamaManager.current_match_id if has_room else "Ninguna")
	start_button.disabled = not has_room


func _on_create_room_button_pressed() -> void:
	status_label.text = "Creando sala..."
	await NakamaManager.create_room()


func _on_join_room_button_pressed() -> void:
	status_label.text = "Uniéndose a sala..."
	await NakamaManager.join_room(join_code_input.text)


func _on_copy_code_button_pressed() -> void:
	if not NakamaManager.current_match_id.is_empty():
		DisplayServer.clipboard_set(NakamaManager.current_match_id)
		status_label.text = "Código copiado al portapapeles."


func _on_team_button_pressed() -> void:
	NakamaManager.toggle_my_team()


func _on_start_button_pressed() -> void:
	await NakamaManager.start_online_match("res://scenes/minigames/neon_race/neon_race.tscn")


func _on_leave_button_pressed() -> void:
	await NakamaManager.leave_room()
	_refresh_room_ui()
	status_label.text = "Saliste de la sala."


func _on_back_button_pressed() -> void:
	await NakamaManager.leave_room()
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")


func _on_match_joined(_match_id: String) -> void:
	status_label.text = "Conectado a la sala."
	_refresh_room_ui()


func _on_match_error(reason: String) -> void:
	status_label.text = reason


func _on_players_updated(players: Dictionary) -> void:
	players_list.clear()
	for user_id in players:
		var info: Dictionary = players[user_id]
		var team_name: String = "Equipo Cian" if int(info.get("team", 0)) == 0 else "Equipo Morado"
		players_list.add_item("%s  —  [%s]" % [info.get("username", "Agente"), team_name])


func _on_match_started(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
