extends Control
## Controlador del Menú Principal de MINDOX (Aventura Fantástica).

const SPECIES_SCENES := {
	"human_male": "res://assets/characters/humans/human_male.glb",
	"human_female": "res://assets/characters/humans/human_female.glb",
	"fox_male": "res://assets/characters/animals/fox_adventurer.glb",
	"fox_female": "res://assets/characters/animals/fox_adventurer.glb",
	"wolf_male": "res://assets/characters/animals/wolf_explorer.glb",
	"wolf_female": "res://assets/characters/animals/wolf_explorer.glb",
	"cat_male": "res://assets/characters/animals/cat_traveler.glb",
	"cat_female": "res://assets/characters/animals/cat_traveler.glb",
	"rabbit_male": "res://assets/characters/animals/rabbit_adventurer.glb",
	"rabbit_female": "res://assets/characters/animals/rabbit_adventurer.glb",
}

@onready var player_name_label: Label = $UIRoot/MainVBox/TopBar/PlayerCard/PlayerRow/NameLabel
@onready var level_label: Label = $UIRoot/MainVBox/TopBar/PlayerCard/PlayerRow/LevelLabel
@onready var coins_label: Label = $UIRoot/MainVBox/TopBar/PlayerCard/PlayerRow/CoinsLabel
@onready var avatar_preview: Node3D = $WorldBackground/SubViewport/PreviewScene/AvatarPivot
@onready var windmill_blades: Node3D = get_node_or_null("WorldBackground/SubViewport/PreviewScene/WindmillBlades")
@onready var ui_root: MarginContainer = $UIRoot


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	NakamaManager.warmup_server()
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
	if is_instance_valid(windmill_blades):
		windmill_blades.rotate_z(delta * 0.55)


func _apply_preview_customization() -> void:
	var key := "%s_%s" % [GameState.species_id, GameState.body_type]
	var model := avatar_preview.get_node_or_null("AdventurerModel")
	if SPECIES_SCENES.has(key) and ResourceLoader.exists(SPECIES_SCENES[key]):
		var packed := load(SPECIES_SCENES[key]) as PackedScene
		if packed:
			var new_model := packed.instantiate() as Node3D
			if new_model:
				new_model.name = "AdventurerModel"
				if model:
					avatar_preview.remove_child(model)
					model.queue_free()
				avatar_preview.add_child(new_model)
				model = new_model

	if model:
		CharacterAppearance.apply_to_model(model, {})
		var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim and anim.has_animation("idle"):
			anim.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
			anim.play("idle")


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
