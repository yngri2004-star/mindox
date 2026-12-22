extends Control
## Pantalla de Selección de Modo de Juego (RUSH, INFILTRADO, MENTAL, SUPERVIVENCIA).

@onready var description_label: Label = $CenterContainer/Panel/Layout/DescriptionLabel


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	description_label.text = "Elige un modo de juego para iniciar la partida."


func _launch_mode(mode_key: String) -> void:
	MissionManager.start_mode(mode_key)
	var scene_path: String = MissionManager.GAME_MODES[mode_key]["entry_scene"]
	get_tree().change_scene_to_file(scene_path)


func _on_rush_button_pressed() -> void:
	_launch_mode("RUSH")


func _on_infiltrado_button_pressed() -> void:
	_launch_mode("INFILTRADO")


func _on_mental_button_pressed() -> void:
	_launch_mode("MENTAL")


func _on_supervivencia_button_pressed() -> void:
	_launch_mode("SUPERVIVENCIA")


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
