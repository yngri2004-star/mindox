extends Control
## Pantalla de Personalización del aventurero (traje, detalle dorado/mágico, accesorio y mochila).

const SUIT_PALETTE := [
	{"name": "Verde Explorador", "color": Color(0.22, 0.56, 0.34, 1.0)},
	{"name": "Azul Cielo", "color": Color(0.2, 0.52, 0.85, 1.0)},
	{"name": "Crema Real", "color": Color(0.86, 0.8, 0.66, 1.0)},
	{"name": "Terracota", "color": Color(0.72, 0.34, 0.22, 1.0)},
	{"name": "Violeta Arcano", "color": Color(0.45, 0.3, 0.68, 1.0)},
]

const VISOR_PALETTE := [
	{"name": "Oro Solar", "color": Color(0.95, 0.78, 0.28, 1.0)},
	{"name": "Turquesa Mar", "color": Color(0.2, 0.82, 0.88, 1.0)},
	{"name": "Esmeralda", "color": Color(0.25, 0.85, 0.45, 1.0)},
	{"name": "Lavanda", "color": Color(0.72, 0.52, 0.95, 1.0)},
	{"name": "Coral", "color": Color(0.95, 0.45, 0.4, 1.0)},
]

const ACCESSORIES := ["Sin accesorio", "Pluma / Antena", "Corona Dorada"]

@onready var suit_option: OptionButton = $CenterContainer/Panel/Layout/SuitRow/SuitOption
@onready var visor_option: OptionButton = $CenterContainer/Panel/Layout/VisorRow/VisorOption
@onready var accessory_option: OptionButton = $CenterContainer/Panel/Layout/AccessoryRow/AccessoryOption
@onready var backpack_check: CheckBox = $CenterContainer/Panel/Layout/BackpackCheck
@onready var preview_rect: ColorRect = $CenterContainer/Panel/Layout/PreviewRow/SuitPreview
@onready var visor_preview: ColorRect = $CenterContainer/Panel/Layout/PreviewRow/VisorPreview


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	for i in range(SUIT_PALETTE.size()):
		suit_option.add_item(SUIT_PALETTE[i]["name"], i)
		if SUIT_PALETTE[i]["color"].is_equal_approx(GameState.suit_color):
			suit_option.selected = i

	for i in range(VISOR_PALETTE.size()):
		visor_option.add_item(VISOR_PALETTE[i]["name"], i)
		if VISOR_PALETTE[i]["color"].is_equal_approx(GameState.visor_color):
			visor_option.selected = i

	for i in range(ACCESSORIES.size()):
		accessory_option.add_item(ACCESSORIES[i], i)
	accessory_option.selected = clampi(GameState.accessory_id, 0, ACCESSORIES.size() - 1)
	backpack_check.button_pressed = GameState.backpack_enabled

	_update_preview()


func _update_preview() -> void:
	preview_rect.color = SUIT_PALETTE[suit_option.selected]["color"]
	visor_preview.color = VISOR_PALETTE[visor_option.selected]["color"]


func _on_suit_option_item_selected(_index: int) -> void:
	_update_preview()


func _on_visor_option_item_selected(_index: int) -> void:
	_update_preview()


func _on_save_button_pressed() -> void:
	GameState.suit_color = SUIT_PALETTE[suit_option.selected]["color"]
	GameState.visor_color = VISOR_PALETTE[visor_option.selected]["color"]
	GameState.accessory_id = accessory_option.selected
	GameState.backpack_enabled = backpack_check.button_pressed
	GameState.save_data()
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
