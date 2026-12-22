extends Control
## Pantalla de Perfil del jugador (datos locales hasta conectar Nakama).

@onready var name_input: LineEdit = $CenterContainer/Panel/Layout/NameRow/NameInput
@onready var stats_label: Label = $CenterContainer/Panel/Layout/StatsLabel
@onready var history_list: ItemList = $CenterContainer/Panel/Layout/HistoryList
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	name_input.text = GameState.player_name
	stats_label.text = "Nivel %d (%d XP)   |   %d Monedas   |   %d Puntos   |   %d Victorias / %d Partidas" % [
		GameState.level,
		GameState.xp,
		GameState.coins,
		GameState.total_score,
		GameState.wins,
		GameState.matches_played,
	]
	history_list.clear()
	var achievements: Array[String] = GameState.get_achievements()
	if not achievements.is_empty():
		history_list.add_item("Logros: " + ", ".join(achievements))

	if GameState.match_history.is_empty():
		history_list.add_item("Aún no hay partidas registradas.")
	else:
		for item in GameState.match_history:
			var status_txt: String = "Victoria" if bool(item.get("won", false)) else "Derrota"
			history_list.add_item("%s — %s (+%d pts)" % [
				str(item.get("mode", "MINDOX")),
				status_txt,
				int(item.get("points", 0)),
			])
	status_label.text = ""


func _on_save_button_pressed() -> void:
	var cleaned: String = name_input.text.strip_edges()
	if cleaned.is_empty():
		status_label.text = "Escribe un nombre válido."
		return
	GameState.player_name = cleaned
	GameState.save_data()
	status_label.text = "Perfil guardado."


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
