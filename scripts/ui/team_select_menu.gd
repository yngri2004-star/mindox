extends Control
## Pantalla de Selección de Equipo (2, 3, 4 o 5 jugadores), formato y rol opcional.

@onready var adventure_label: Label = $CenterContainer/Panel/Layout/AdventureLabel
@onready var team_size_label: Label = $CenterContainer/Panel/Layout/SizeStatusLabel
@onready var format_option: OptionButton = $CenterContainer/Panel/Layout/OptionsRow/FormatOption
@onready var role_option: OptionButton = $CenterContainer/Panel/Layout/OptionsRow/RoleOption


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	adventure_label.text = "Aventura: %s" % MissionManager.get_mode_title()

	format_option.add_item("Cooperativo (1 Equipo)", 0)
	format_option.add_item("Competitivo (2 Equipos)", 1)
	format_option.selected = 0 if MissionManager.selected_match_format == "COOP" else 1

	for i in range(MissionManager.ROLES.size()):
		role_option.add_item(MissionManager.ROLES[i], i)
		if MissionManager.ROLES[i] == MissionManager.selected_role:
			role_option.selected = i

	_update_size_label()


func _select_size(size: int) -> void:
	MissionManager.selected_team_size = size
	_update_size_label()


func _update_size_label() -> void:
	team_size_label.text = "Tamaño elegido: Equipo de %d jugadores" % MissionManager.selected_team_size


func _save_choices() -> void:
	MissionManager.selected_match_format = "COOP" if format_option.selected == 0 else "VERSUS"
	MissionManager.selected_role = MissionManager.ROLES[role_option.selected]


func _on_size_2_pressed() -> void:
	_select_size(2)


func _on_size_3_pressed() -> void:
	_select_size(3)


func _on_size_4_pressed() -> void:
	_select_size(4)


func _on_size_5_pressed() -> void:
	_select_size(5)


func _on_online_button_pressed() -> void:
	_save_choices()
	if NakamaManager.session != null and not NakamaManager.session.is_expired():
		get_tree().change_scene_to_file("res://scenes/lobby/lobby_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/menus/auth_menu.tscn")


func _on_solo_button_pressed() -> void:
	_save_choices()
	get_tree().change_scene_to_file(MissionManager.get_entry_scene())


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/mode_select_menu.tscn")
