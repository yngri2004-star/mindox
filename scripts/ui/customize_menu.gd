extends Control
## Pantalla de Personalización del personaje futurista (traje, visor neón y accesorio).

const SUIT_PALETTE := [
	{"name": "Azul Noche", "color": Color(0.11, 0.16, 0.28, 1.0)},
	{"name": "Negro Carbón", "color": Color(0.08, 0.09, 0.12, 1.0)},
	{"name": "Morado Tec", "color": Color(0.28, 0.12, 0.45, 1.0)},
	{"name": "Blanco Titanio", "color": Color(0.75, 0.82, 0.9, 1.0)},
	{"name": "Carmesí", "color": Color(0.45, 0.1, 0.18, 1.0)},
]

const VISOR_PALETTE := [
	{"name": "Cian Neón", "color": Color(0.0, 0.9, 1.0, 1.0)},
	{"name": "Morado Neón", "color": Color(0.72, 0.25, 1.0, 1.0)},
	{"name": "Verde Neón", "color": Color(0.15, 1.0, 0.55, 1.0)},
	{"name": "Ámbar Solar", "color": Color(1.0, 0.78, 0.15, 1.0)},
	{"name": "Rosa Neón", "color": Color(1.0, 0.2, 0.65, 1.0)},
]

const ACCESSORIES := ["Estándar (Sin accesorio)", "Antena Táctica", "Halo Neón"]

@onready var suit_option: OptionButton = $CenterContainer/Panel/Layout/SuitRow/SuitOption
@onready var visor_option: OptionButton = $CenterContainer/Panel/Layout/VisorRow/VisorOption
@onready var accessory_option: OptionButton = $CenterContainer/Panel/Layout/AccessoryRow/AccessoryOption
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
	GameState.save_data()
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
