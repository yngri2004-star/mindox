extends Control
## Controlador del Menú Principal de MINDOX.

@onready var player_label: Label = $CenterContainer/MainPanel/Layout/PlayerLabel


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player_label.text = "Agente: %s" % GameState.player_name


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_modes_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/mode_select_menu.tscn")


func _on_multiplayer_button_pressed() -> void:
	if NakamaManager.session != null and not NakamaManager.session.is_expired():
		get_tree().change_scene_to_file("res://scenes/lobby/lobby_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/menus/auth_menu.tscn")


func _on_neon_race_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/minigames/neon_race/neon_race.tscn")


func _on_mind_test_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/minigames/mind_test/mind_test.tscn")


func _on_core_hack_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/minigames/core_hack/core_hack.tscn")


func _on_profile_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/profile_menu.tscn")


func _on_customize_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/customize_menu.tscn")


func _on_settings_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/settings_menu.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
