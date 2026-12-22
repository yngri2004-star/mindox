extends Control
## Pantalla visual de Selección de Aventuras (6 modos en tarjetas claras).

@onready var cards_grid: GridContainer = $MarginContainer/VBox/ScrollContainer/CardsGrid


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_adventure_cards()


func _build_adventure_cards() -> void:
	for child in cards_grid.get_children():
		child.queue_free()

	for mode_key in MissionManager.GAME_MODES:
		var info: Dictionary = MissionManager.GAME_MODES[mode_key]
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(330, 195)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)
		card.add_child(vbox)

		var title := Label.new()
		title.text = str(info["title"])
		title.add_theme_font_size_override("font_size", 22)
		title.add_theme_color_override("font_color", Color(0.14, 0.42, 0.72, 1))
		vbox.add_child(title)

		var desc := Label.new()
		desc.text = str(info["description"])
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		desc.add_theme_font_size_override("font_size", 15)
		vbox.add_child(desc)

		var meta := Label.new()
		meta.text = "%s  ·  %s  ·  %s" % [info["type"], info["team_range"], info["duration"]]
		meta.add_theme_font_size_override("font_size", 14)
		meta.add_theme_color_override("font_color", Color(0.2, 0.54, 0.34, 1))
		vbox.add_child(meta)

		var btn := Button.new()
		btn.text = "SELECCIONAR"
		btn.pressed.connect(_on_mode_chosen.bind(mode_key))
		vbox.add_child(btn)

		cards_grid.add_child(card)


func _on_mode_chosen(mode_key: String) -> void:
	MissionManager.start_mode(mode_key)
	get_tree().change_scene_to_file("res://scenes/menus/team_select_menu.tscn")


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
