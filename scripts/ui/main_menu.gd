extends Control
## Controlador del Menú Principal de MINDOX (Aventura Fantástica).

@onready var player_name_label: Label = $UIRoot/MainVBox/TopBar/PlayerCard/PlayerRow/NameLabel
@onready var level_label: Label = $UIRoot/MainVBox/TopBar/PlayerCard/PlayerRow/LevelLabel
@onready var coins_label: Label = $UIRoot/MainVBox/TopBar/PlayerCard/PlayerRow/CoinsLabel
@onready var avatar_preview: Node3D = $WorldBackground/SubViewport/PreviewScene/AvatarPivot
@onready var ui_root: MarginContainer = $UIRoot


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player_name_label.text = GameState.player_name
	level_label.text = "Niv. %d" % GameState.level
	coins_label.text = "%d Monedas" % GameState.coins
	_apply_preview_customization()

	ui_root.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(ui_root, "modulate:a", 1.0, 0.25)


func _process(delta: float) -> void:
	if is_instance_valid(avatar_preview):
		avatar_preview.rotate_y(delta * 0.45)


func _apply_preview_customization() -> void:
	var body_mesh := avatar_preview.get_node_or_null("BodyMesh") as MeshInstance3D
	if body_mesh:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = GameState.suit_color
		mat.roughness = 0.45
		body_mesh.material_override = mat

	var visor_mat := StandardMaterial3D.new()
	visor_mat.albedo_color = GameState.visor_color
	visor_mat.emission_enabled = true
	visor_mat.emission = GameState.visor_color
	visor_mat.emission_energy_multiplier = 0.8

	var visor_mesh := avatar_preview.get_node_or_null("VisorMesh") as MeshInstance3D
	if visor_mesh:
		visor_mesh.material_override = visor_mat

	var antenna := avatar_preview.get_node_or_null("AntennaAccessory") as MeshInstance3D
	var halo := avatar_preview.get_node_or_null("HaloAccessory") as MeshInstance3D
	if antenna:
		antenna.visible = GameState.accessory_id == 1
		antenna.material_override = visor_mat
	if halo:
		halo.visible = GameState.accessory_id == 2
		halo.material_override = visor_mat


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/mode_select_menu.tscn")


func _on_hub_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_multiplayer_button_pressed() -> void:
	if NakamaManager.session != null and not NakamaManager.session.is_expired():
		get_tree().change_scene_to_file("res://scenes/lobby/lobby_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/menus/auth_menu.tscn")


func _on_customize_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/customize_menu.tscn")


func _on_profile_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/profile_menu.tscn")


func _on_settings_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/settings_menu.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
