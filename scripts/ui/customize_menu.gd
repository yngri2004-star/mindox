extends Control
## Menú Principal de Personalización 3D (Piel, Cabello, Rostro, Ropa, Mochilas, Accesorios).

const SKIN_PALETTE := [
	{"name": "Piel Clara", "color": Color(0.97, 0.85, 0.76, 1.0)},
	{"name": "Piel Cálida", "color": Color(0.94, 0.78, 0.65, 1.0)},
	{"name": "Piel Trigueña", "color": Color(0.82, 0.62, 0.45, 1.0)},
	{"name": "Piel Canela", "color": Color(0.66, 0.45, 0.31, 1.0)},
	{"name": "Piel Oscura", "color": Color(0.42, 0.27, 0.18, 1.0)},
]

const HAIR_STYLES := ["Corto", "Largo", "Rizado", "Recogido", "Ondulado"]

const HAIR_COLORS := [
	{"name": "Castaño", "color": Color(0.26, 0.16, 0.1, 1.0)},
	{"name": "Negro", "color": Color(0.09, 0.09, 0.11, 1.0)},
	{"name": "Rubio Dorado", "color": Color(0.85, 0.68, 0.28, 1.0)},
	{"name": "Cobrizo", "color": Color(0.68, 0.25, 0.14, 1.0)},
	{"name": "Plata Mágico", "color": Color(0.8, 0.85, 0.92, 1.0)},
	{"name": "Azul Fantasía", "color": Color(0.22, 0.56, 0.88, 1.0)},
]

const SUIT_PALETTE := [
	{"name": "Verde Explorador", "color": Color(0.22, 0.56, 0.34, 1.0)},
	{"name": "Azul Cielo", "color": Color(0.2, 0.52, 0.85, 1.0)},
	{"name": "Crema Real", "color": Color(0.86, 0.8, 0.66, 1.0)},
	{"name": "Terracota", "color": Color(0.72, 0.34, 0.22, 1.0)},
	{"name": "Violeta Arcano", "color": Color(0.45, 0.3, 0.68, 1.0)},
	{"name": "Rosa Pastel", "color": Color(0.92, 0.52, 0.64, 1.0)},
	{"name": "Rojo Rubí", "color": Color(0.78, 0.22, 0.24, 1.0)},
	{"name": "Turquesa Mar", "color": Color(0.18, 0.68, 0.72, 1.0)},
	{"name": "Amarillo Sol", "color": Color(0.94, 0.76, 0.24, 1.0)},
	{"name": "Negro Carbón", "color": Color(0.16, 0.17, 0.20, 1.0)},
]

const ACCENT_PALETTE := [
	{"name": "Oro Solar", "color": Color(0.95, 0.78, 0.28, 1.0)},
	{"name": "Turquesa Mar", "color": Color(0.2, 0.82, 0.88, 1.0)},
	{"name": "Esmeralda", "color": Color(0.25, 0.85, 0.45, 1.0)},
	{"name": "Lavanda", "color": Color(0.72, 0.52, 0.95, 1.0)},
	{"name": "Coral", "color": Color(0.95, 0.45, 0.4, 1.0)},
]

const TOP_STYLES := ["Camiseta Básica", "Chaqueta de Aventura", "Sudadera con Capucha"]
const PANTS_STYLES := ["Pantalón Largo / Jeans", "Pantalón Corto", "Pantalón Táctico"]
const BOOTS_STYLES := ["Botas de Aventura", "Zapatillas Deportivas"]

const PANTS_PALETTE := [
	{"name": "Jeans Azul", "color": Color(0.2, 0.28, 0.42, 1.0)},
	{"name": "Gris Deportivo", "color": Color(0.32, 0.35, 0.4, 1.0)},
	{"name": "Caqui Aventura", "color": Color(0.56, 0.48, 0.34, 1.0)},
	{"name": "Negro Táctico", "color": Color(0.18, 0.22, 0.26, 1.0)},
	{"name": "Rosa Pastel", "color": Color(0.92, 0.52, 0.64, 1.0)},
	{"name": "Lila Mágico", "color": Color(0.45, 0.3, 0.68, 1.0)},
	{"name": "Azul Cielo", "color": Color(0.22, 0.58, 0.82, 1.0)},
	{"name": "Rojo Rubí", "color": Color(0.78, 0.22, 0.24, 1.0)},
	{"name": "Verde Bosque", "color": Color(0.22, 0.56, 0.34, 1.0)},
	{"name": "Blanco Crema", "color": Color(0.92, 0.90, 0.84, 1.0)},
]

const BOOTS_PALETTE := [
	{"name": "Cuero Marrón", "color": Color(0.38, 0.24, 0.14, 1.0)},
	{"name": "Negro Urbano", "color": Color(0.15, 0.16, 0.19, 1.0)},
	{"name": "Blanco Nieve", "color": Color(0.92, 0.92, 0.95, 1.0)},
	{"name": "Azul Deportivo", "color": Color(0.2, 0.48, 0.82, 1.0)},
	{"name": "Rojo Rubí", "color": Color(0.78, 0.22, 0.28, 1.0)},
	{"name": "Rosa Pastel", "color": Color(0.92, 0.52, 0.64, 1.0)},
	{"name": "Dorado Real", "color": Color(0.86, 0.68, 0.24, 1.0)},
	{"name": "Lila Mágico", "color": Color(0.45, 0.3, 0.68, 1.0)},
	{"name": "Verde Bosque", "color": Color(0.22, 0.56, 0.34, 1.0)},
	{"name": "Beige Crema", "color": Color(0.82, 0.74, 0.58, 1.0)},
]

const BACKPACK_STYLES := [
	"Sin Mochila",
	"Mochila Explorador",
	"Mochila Deportiva",
	"Mochila de Aventura",
	"Mochila Tecnológica",
	"Mochila Construcción",
	"Mochila Expedición",
	"Mochila Legendaria",
]

const CATALOG_CARD_SCENE := preload("res://scenes/customization/catalog_item_card.tscn")

const BACKPACK_CATALOG := [
	{"style": 0, "name": "Sin Mochila", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/backpacks/bp_0.png"},
	{"style": 1, "name": "Explorador", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/backpacks/bp_1.png"},
	{"style": 2, "name": "Deportiva", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/backpacks/bp_2.png"},
	{"style": 3, "name": "De Aventura", "rarity": "Poco común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/backpacks/bp_3.png"},
	{"style": 4, "name": "Tecnológica", "rarity": "Épico", "price": 120, "shop_id": "bp_tech", "thumb": "res://assets/thumbnails/backpacks/bp_4.png"},
	{"style": 5, "name": "Construcción", "rarity": "Poco común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/backpacks/bp_5.png"},
	{"style": 6, "name": "Expedición", "rarity": "Raro", "price": 90, "shop_id": "bp_expedition", "thumb": "res://assets/thumbnails/backpacks/bp_6.png"},
	{"style": 7, "name": "Alada Legendaria", "rarity": "Legendario", "price": 220, "shop_id": "bp_legend", "thumb": "res://assets/thumbnails/backpacks/bp_7.png"},
]

const HAIR_CATALOG := [
	{"style": 0, "name": "Corto Clásico", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/hair/hair_0.png"},
	{"style": 1, "name": "Largo Aventura", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/hair/hair_1.png"},
	{"style": 2, "name": "Rizado Natural", "rarity": "Poco común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/hair/hair_2.png"},
	{"style": 3, "name": "Coleta Alta", "rarity": "Poco común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/hair/hair_3.png"},
	{"style": 4, "name": "Ondulado Suave", "rarity": "Raro", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/hair/hair_4.png"},
]

const TOP_CATALOG := [
	{"style": 0, "name": "Camiseta Básica", "rarity": "Común", "price": 0, "shop_id": "", "default_color": Color(0.22, 0.56, 0.34, 1.0), "thumb": "res://assets/thumbnails/clothing/top_0.png"},
	{"style": 1, "name": "Chaqueta Aventura", "rarity": "Poco común", "price": 60, "shop_id": "top_jacket", "default_color": Color(0.2, 0.52, 0.85, 1.0), "thumb": "res://assets/thumbnails/clothing/top_1.png"},
	{"style": 2, "name": "Sudadera Capucha", "rarity": "Raro", "price": 85, "shop_id": "top_hoodie", "default_color": Color(0.45, 0.3, 0.68, 1.0), "thumb": "res://assets/thumbnails/clothing/top_2.png"},
	{"style": 3, "name": "Blusa Elegante", "rarity": "Poco común", "price": 0, "shop_id": "", "default_color": Color(0.92, 0.52, 0.64, 1.0), "thumb": "res://assets/thumbnails/clothing/top_3.png"},
	{"style": 4, "name": "Polo Deportivo", "rarity": "Común", "price": 0, "shop_id": "", "default_color": Color(0.18, 0.68, 0.72, 1.0), "thumb": "res://assets/thumbnails/clothing/top_4.png"},
	{"style": 5, "name": "Chaleco Explorador", "rarity": "Poco común", "price": 0, "shop_id": "", "default_color": Color(0.72, 0.34, 0.22, 1.0), "thumb": "res://assets/thumbnails/clothing/top_5.png"},
	{"style": 6, "name": "Túnica Mágica", "rarity": "Épico", "price": 0, "shop_id": "", "default_color": Color(0.45, 0.3, 0.68, 1.0), "thumb": "res://assets/thumbnails/clothing/top_6.png"},
]

const PANTS_CATALOG := [
	{"style": 0, "name": "Pantalón / Jeans", "rarity": "Común", "price": 0, "shop_id": "", "default_color": Color(0.2, 0.28, 0.42, 1.0), "thumb": "res://assets/thumbnails/clothing/pants_0.png"},
	{"style": 1, "name": "Shorts Aventura", "rarity": "Común", "price": 0, "shop_id": "", "default_color": Color(0.56, 0.48, 0.34, 1.0), "thumb": "res://assets/thumbnails/clothing/pants_1.png"},
	{"style": 2, "name": "Pantalón Táctico", "rarity": "Poco común", "price": 0, "shop_id": "", "default_color": Color(0.18, 0.22, 0.26, 1.0), "thumb": "res://assets/thumbnails/clothing/pants_2.png"},
	{"style": 3, "name": "Falda Plisada", "rarity": "Poco común", "price": 0, "shop_id": "", "default_color": Color(0.92, 0.52, 0.64, 1.0), "thumb": "res://assets/thumbnails/clothing/pants_3.png"},
	{"style": 4, "name": "Falda Larga", "rarity": "Raro", "price": 0, "shop_id": "", "default_color": Color(0.45, 0.3, 0.68, 1.0), "thumb": "res://assets/thumbnails/clothing/pants_4.png"},
	{"style": 5, "name": "Vestido Aventura", "rarity": "Épico", "price": 0, "shop_id": "", "default_color": Color(0.22, 0.58, 0.82, 1.0), "thumb": "res://assets/thumbnails/clothing/pants_5.png"},
]

const SHOES_CATALOG := [
	{"style": 0, "name": "Botas Aventura", "rarity": "Común", "price": 0, "shop_id": "", "default_color": Color(0.38, 0.24, 0.14, 1.0), "thumb": "res://assets/thumbnails/clothing/shoes_0.png"},
	{"style": 1, "name": "Zapatillas Sport", "rarity": "Común", "price": 0, "shop_id": "", "default_color": Color(0.2, 0.48, 0.82, 1.0), "thumb": "res://assets/thumbnails/clothing/shoes_1.png"},
	{"style": 2, "name": "Botines Urbanos", "rarity": "Poco común", "price": 0, "shop_id": "", "default_color": Color(0.15, 0.16, 0.19, 1.0), "thumb": "res://assets/thumbnails/clothing/shoes_2.png"},
	{"style": 3, "name": "Tacos Elegantes", "rarity": "Raro", "price": 0, "shop_id": "", "default_color": Color(0.78, 0.22, 0.28, 1.0), "thumb": "res://assets/thumbnails/clothing/shoes_3.png"},
	{"style": 4, "name": "Botas Largas", "rarity": "Raro", "price": 0, "shop_id": "", "default_color": Color(0.32, 0.20, 0.12, 1.0), "thumb": "res://assets/thumbnails/clothing/shoes_4.png"},
	{"style": 5, "name": "Sandalias Aventura", "rarity": "Poco común", "price": 0, "shop_id": "", "default_color": Color(0.56, 0.36, 0.20, 1.0), "thumb": "res://assets/thumbnails/clothing/shoes_5.png"},
]

const ACCESSORY_CATALOG := [
	{"style": 0, "name": "Sin Sombrero", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/accessories/acc_0.png"},
	{"style": 1, "name": "Gorra Deportiva", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/accessories/acc_1.png"},
	{"style": 2, "name": "Sombrero Explorador", "rarity": "Común", "price": 45, "shop_id": "acc_hat", "thumb": "res://assets/thumbnails/accessories/acc_2.png"},
	{"style": 3, "name": "Corona Dorada", "rarity": "Legendario", "price": 180, "shop_id": "acc_crown", "thumb": "res://assets/thumbnails/accessories/acc_3.png"},
]

const BACKPACK_COLORS := [
	{"name": "Cuero Tierra", "color": Color(0.56, 0.36, 0.2, 1.0)},
	{"name": "Verde Bosque", "color": Color(0.2, 0.48, 0.28, 1.0)},
	{"name": "Azul Cielo", "color": Color(0.2, 0.52, 0.85, 1.0)},
	{"name": "Rojo Aventura", "color": Color(0.72, 0.22, 0.2, 1.0)},
	{"name": "Crema Dorado", "color": Color(0.82, 0.75, 0.58, 1.0)},
]

const ACCESSORIES := ["Sin sombrero", "Gorra Deportiva", "Sombrero Explorador", "Corona Dorada"]

const MAIN_CATEGORY_META := [
	{
		"title": "PERSONAJE",
		"subtitle": "Especie y rostro",
		"shape": "res://assets/ui/celestial/shape_shield_plaque.png",
		"thumb": "res://assets/thumbnails/humans/human_male.png",
		"arc_offset": 0,
		"color": Color(0.16, 0.62, 0.94, 1.0),
	},
	{
		"title": "APARIENCIA",
		"subtitle": "Cabello y detalles",
		"shape": "res://assets/ui/celestial/shape_gem_medallion.png",
		"thumb": "res://assets/thumbnails/hair/hair_1.png",
		"arc_offset": 10,
		"color": Color(0.56, 0.34, 0.88, 1.0),
	},
	{
		"title": "VESTIMENTA",
		"subtitle": "Ropa y calzado",
		"shape": "res://assets/ui/celestial/shape_explorer_badge.png",
		"thumb": "res://assets/thumbnails/clothing/top_1.png",
		"arc_offset": 16,
		"color": Color(0.18, 0.70, 0.42, 1.0),
	},
	{
		"title": "ACCESORIOS",
		"subtitle": "Mochilas y equipo",
		"shape": "res://assets/ui/celestial/shape_hex_leaf.png",
		"thumb": "res://assets/thumbnails/backpacks/bp_3.png",
		"arc_offset": 10,
		"color": Color(0.14, 0.68, 0.76, 1.0),
	},
	{
		"title": "ESPECIALIDAD",
		"subtitle": "Roles y tienda",
		"shape": "res://assets/ui/celestial/shape_royal_crest.png",
		"thumb": "res://assets/thumbnails/accessories/acc_3.png",
		"arc_offset": 0,
		"color": Color(0.94, 0.56, 0.16, 1.0),
	},
]

const CATEGORY_SECTIONS := [
	{
		"title": "PERSONAJE",
		"color": Color(0.14, 0.58, 0.92, 1.0),
		"items": [
			{"id": "species", "icon": "🦊", "label": "Especies", "sub": "Humanos y Animales", "color": Color(0.16, 0.62, 0.94, 1.0)},
			{"id": "skin", "icon": "🎨", "label": "Piel y Pelaje", "sub": "Tonos naturales", "color": Color(0.94, 0.54, 0.22, 1.0)},
			{"id": "face", "icon": "😎", "label": "Rostro y Ojos", "sub": "Expresión y visores", "color": Color(0.94, 0.36, 0.44, 1.0)},
		],
	},
	{
		"title": "APARIENCIA",
		"color": Color(0.56, 0.34, 0.88, 1.0),
		"items": [
			{"id": "hair", "icon": "✂️", "label": "Cabello", "sub": "Cortes y colores", "color": Color(0.56, 0.34, 0.88, 1.0)},
			{"id": "accent", "icon": "✨", "label": "Detalles", "sub": "Brillos y acentos", "color": Color(0.92, 0.66, 0.14, 1.0)},
		],
	},
	{
		"title": "VESTIMENTA",
		"color": Color(0.18, 0.70, 0.42, 1.0),
		"items": [
			{"id": "suit", "icon": "👕", "label": "Ropa", "sub": "Camisas y blusas", "color": Color(0.18, 0.70, 0.42, 1.0)},
			{"id": "pants", "icon": "👖", "label": "Pantalones", "sub": "Shorts y faldas", "color": Color(0.12, 0.68, 0.76, 1.0)},
			{"id": "shoes", "icon": "🥾", "label": "Calzado", "sub": "Botas y tacos", "color": Color(0.90, 0.38, 0.60, 1.0)},
		],
	},
	{
		"title": "ACCESORIOS",
		"color": Color(0.94, 0.48, 0.28, 1.0),
		"items": [
			{"id": "head", "icon": "👑", "label": "Cabeza", "sub": "Gorras y coronas", "color": Color(0.92, 0.68, 0.14, 1.0)},
			{"id": "neck", "icon": "🧣", "label": "Cuello", "sub": "Bufandas y amuletos", "color": Color(0.94, 0.42, 0.36, 1.0)},
			{"id": "hands", "icon": "🧤", "label": "Brazos / Manos", "sub": "Relojes y guantes", "color": Color(0.20, 0.56, 0.90, 1.0)},
			{"id": "waist", "icon": "🧰", "label": "Cintura", "sub": "Bolsos y cinturones", "color": Color(0.92, 0.52, 0.20, 1.0)},
			{"id": "backpack", "icon": "🎒", "label": "Espalda", "sub": "Mochilas y alas", "color": Color(0.16, 0.66, 0.48, 1.0)},
			{"id": "pets", "icon": "🧚", "label": "Mascotas", "sub": "Compañeros mágicos", "color": Color(0.60, 0.36, 0.90, 1.0)},
		],
	},
	{
		"title": "ESPECIALIDAD",
		"color": Color(0.96, 0.62, 0.14, 1.0),
		"items": [
			{"id": "profession", "icon": "🧭", "label": "Profesión", "sub": "Roles de aventura", "color": Color(0.12, 0.64, 0.78, 1.0)},
			{"id": "shop", "icon": "🛒", "label": "Tienda", "sub": "Desbloquea equipo", "color": Color(0.94, 0.58, 0.14, 1.0)},
		],
	},
]

const BODY_BUILDS := ["Estándar", "Atlético", "Ligero"]

@onready var categories_box: VBoxContainer = $MarginContainer/RootVBox/BodyHBox/CategoriesPanel/Scroll/CategoriesBox
@onready var options_title: Label = $MarginContainer/RootVBox/BodyHBox/OptionsPanel/InnerMargin/OptionsVBox/OptionsTitle
@onready var subcat_flow: HFlowContainer = $MarginContainer/RootVBox/BodyHBox/OptionsPanel/InnerMargin/OptionsVBox/SubcategoriesFlow
@onready var options_scroll: ScrollContainer = $MarginContainer/RootVBox/BodyHBox/OptionsPanel/InnerMargin/OptionsVBox/Scroll
@onready var options_box: VBoxContainer = $MarginContainer/RootVBox/BodyHBox/OptionsPanel/InnerMargin/OptionsVBox/Scroll/OptionsBox
@onready var info_title: Label = $MarginContainer/RootVBox/BodyHBox/OptionsPanel/InnerMargin/OptionsVBox/ItemInfoStrip/InfoVBox/InfoTitle
@onready var info_detail: Label = $MarginContainer/RootVBox/BodyHBox/OptionsPanel/InnerMargin/OptionsVBox/ItemInfoStrip/InfoVBox/InfoDetail
@onready var preview_viewport_container: SubViewportContainer = $SubViewportContainer
@onready var preview_stage: Node3D = $SubViewportContainer/SubViewport/CharacterPreviewStage
@onready var status_label: Label = $MarginContainer/RootVBox/BottomBar/StatusLabel
@onready var coins_label: Label = $MarginContainer/RootVBox/HeaderRow/CoinsPill/CoinsLabel
@onready var preview_controls_row: HBoxContainer = $MarginContainer/RootVBox/BottomBar/ControlsTray/PreviewControlsRow

var _draft: Dictionary = {}
var _dragging: bool = false
var _shop_rarity_filter: String = "Todas"
var _selected_bp_preview: int = -1
var _selected_top_preview: int = -1
var _selected_acc_preview: int = -1
var _selected_shop_id: String = ""
var _current_category: String = ""
var _current_section_idx: int = 0
var _main_plaque_nodes: Array[Control] = []
var _category_meta: Dictionary = {}
var _sticky_info_title: String = ""
var _sticky_info_detail: String = ""


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_load_draft_from_state()
	_style_preview_controls()
	_update_coins_badge()
	_build_categories()
	_select_category("species")
	_refresh_3d_preview()
	preview_viewport_container.gui_input.connect(_on_preview_gui_input)


func _update_coins_badge() -> void:
	if is_instance_valid(coins_label):
		coins_label.text = "🪙 %d Monedas" % GameState.coins


func _style_preview_controls() -> void:
	if not is_instance_valid(preview_controls_row):
		return
	var seal_tex := preload("res://assets/ui/celestial/btn_celestial_seal.png")
	var save_btn := get_node_or_null("MarginContainer/RootVBox/BottomBar/SaveButton") as Button
	if save_btn:
		var st_gold := StyleBoxFlat.new()
		st_gold.bg_color = Color(0.96, 0.86, 0.74, 1.0)
		st_gold.set_corner_radius_all(10)
		st_gold.set_border_width_all(2)
		st_gold.border_color = Color(0.76, 0.54, 0.24, 1.0)
		st_gold.content_margin_left = 22
		st_gold.content_margin_right = 22
		st_gold.content_margin_top = 8
		st_gold.content_margin_bottom = 8
		var st_gold_hover := st_gold.duplicate() as StyleBoxFlat
		st_gold_hover.bg_color = Color(0.99, 0.91, 0.82, 1.0)
		save_btn.add_theme_stylebox_override("normal", st_gold)
		save_btn.add_theme_stylebox_override("hover", st_gold_hover)
		save_btn.add_theme_stylebox_override("pressed", st_gold)
		save_btn.add_theme_color_override("font_color", Color(0.22, 0.13, 0.08, 1.0))
		save_btn.add_theme_color_override("font_hover_color", Color(0.14, 0.08, 0.04, 1.0))
		save_btn.add_theme_font_size_override("font_size", 16)

	for child in preview_controls_row.get_children():
		if child is Button:
			var btn := child as Button
			var st := StyleBoxFlat.new()
			st.bg_color = Color(0.95, 0.84, 0.72, 0.98)
			st.set_corner_radius_all(8)
			st.set_border_width_all(2)
			st.border_color = Color(0.68, 0.48, 0.24, 1.0)
			st.content_margin_left = 12
			st.content_margin_right = 12
			st.content_margin_top = 6
			st.content_margin_bottom = 6
			btn.add_theme_stylebox_override("normal", st)
			btn.add_theme_color_override("font_color", Color(0.22, 0.13, 0.08, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.14, 0.08, 0.04, 1.0))
			var st_hover := st.duplicate() as StyleBoxFlat
			st_hover.bg_color = Color(0.99, 0.90, 0.80, 1.0)
			btn.add_theme_stylebox_override("hover", st_hover)


func _load_draft_from_state() -> void:
	_draft = {
		"species_id": GameState.species_id,
		"body_type": GameState.body_type,
		"body_build": GameState.body_build,
		"skin_color": GameState.skin_color,
		"hair_style": GameState.hair_style,
		"hair_color": GameState.hair_color,
		"face_expression": GameState.face_expression,
		"glasses_enabled": GameState.glasses_enabled,
		"face_acc_id": GameState.face_acc_id,
		"neck_id": GameState.neck_id,
		"hands_id": GameState.hands_id,
		"waist_id": GameState.waist_id,
		"back_extra_id": GameState.back_extra_id,
		"pet_id": GameState.pet_id,
		"suit_color": GameState.suit_color,
		"top_style": GameState.top_style,
		"pants_color": GameState.pants_color,
		"pants_style": GameState.pants_style,
		"boots_color": GameState.boots_color,
		"boots_style": GameState.boots_style,
		"visor_color": GameState.visor_color,
		"accessory_id": GameState.accessory_id,
		"scarf_enabled": GameState.scarf_enabled,
		"gloves_enabled": GameState.gloves_enabled,
		"backpack_enabled": GameState.backpack_enabled,
		"backpack_style": GameState.backpack_style,
		"backpack_color": GameState.backpack_color,
		"profession_id": GameState.profession_id,
	}


func _build_categories() -> void:
	for child in categories_box.get_children():
		child.queue_free()
	_main_plaque_nodes.clear()
	_category_meta.clear()

	for sec_idx in CATEGORY_SECTIONS.size():
		var sec: Dictionary = CATEGORY_SECTIONS[sec_idx]
		for cat in sec["items"]:
			_category_meta[str(cat["id"])] = cat

		var meta: Dictionary = MAIN_CATEGORY_META[sec_idx]
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", int(meta["arc_offset"]))
		margin.mouse_filter = Control.MOUSE_FILTER_PASS

		var plaque := PanelContainer.new()
		plaque.custom_minimum_size = Vector2(204, 68)
		plaque.mouse_filter = Control.MOUSE_FILTER_STOP
		plaque.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var p_st := StyleBoxFlat.new()
		p_st.bg_color = Color(0.96, 0.88, 0.78, 0.97)
		p_st.set_corner_radius_all(12)
		p_st.set_border_width_all(2)
		p_st.border_color = Color(0.74, 0.54, 0.24, 1.0)
		p_st.shadow_color = Color(0.10, 0.06, 0.03, 0.22)
		p_st.shadow_size = 4
		p_st.content_margin_left = 10
		p_st.content_margin_right = 10
		p_st.content_margin_top = 6
		p_st.content_margin_bottom = 6
		plaque.add_theme_stylebox_override("panel", p_st)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plaque.add_child(row)

		var icon_frame := PanelContainer.new()
		icon_frame.custom_minimum_size = Vector2(46, 46)
		icon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic_st := StyleBoxFlat.new()
		ic_st.bg_color = Color(0.98, 0.92, 0.85, 0.98)
		ic_st.set_corner_radius_all(8)
		ic_st.set_border_width_all(1)
		ic_st.border_color = Color(0.74, 0.54, 0.24, 0.95)
		ic_st.content_margin_left = 3
		ic_st.content_margin_right = 3
		ic_st.content_margin_top = 3
		ic_st.content_margin_bottom = 3
		icon_frame.add_theme_stylebox_override("panel", ic_st)

		var thumb := TextureRect.new()
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists(meta["thumb"]):
			thumb.texture = load(meta["thumb"]) as Texture2D
		icon_frame.add_child(thumb)
		row.add_child(icon_frame)

		var txt_col := VBoxContainer.new()
		txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_col.alignment = BoxContainer.ALIGNMENT_CENTER
		txt_col.add_theme_constant_override("separation", 1)
		txt_col.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var t_lbl := Label.new()
		t_lbl.text = meta["title"]
		t_lbl.add_theme_font_size_override("font_size", 13)
		t_lbl.add_theme_color_override("font_color", Color(0.16, 0.10, 0.06, 1))
		txt_col.add_child(t_lbl)

		var s_lbl := Label.new()
		s_lbl.text = meta["subtitle"]
		s_lbl.add_theme_font_size_override("font_size", 10)
		s_lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.15, 1))
		txt_col.add_child(s_lbl)

		row.add_child(txt_col)

		var captured_idx := sec_idx
		plaque.gui_input.connect(func(ev: InputEvent) -> void:
			var clicked := (ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (ev as InputEventMouseButton).pressed) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
			if clicked:
				var first_id: String = str(CATEGORY_SECTIONS[captured_idx]["items"][0]["id"])
				_select_category(first_id)
		)
		plaque.mouse_entered.connect(func() -> void:
			plaque.pivot_offset = plaque.size * 0.5
			var tw := plaque.create_tween().set_parallel(true)
			tw.tween_property(plaque, "scale", Vector2(1.04, 1.04), 0.12).set_trans(Tween.TRANS_SINE)
			tw.tween_property(plaque, "modulate", Color(1.10, 1.06, 0.98, 1.0), 0.12)
		)
		plaque.mouse_exited.connect(func() -> void:
			plaque.pivot_offset = plaque.size * 0.5
			var is_act := (_current_section_idx == captured_idx)
			var tw := plaque.create_tween().set_parallel(true)
			tw.tween_property(plaque, "scale", Vector2(1.04, 1.04) if is_act else Vector2.ONE, 0.12).set_trans(Tween.TRANS_SINE)
			tw.tween_property(plaque, "modulate", Color(1.08, 1.05, 0.96, 1.0) if is_act else Color(0.88, 0.92, 0.96, 0.88), 0.12)
		)

		margin.add_child(plaque)
		categories_box.add_child(margin)
		_main_plaque_nodes.append(plaque)
	_refresh_category_styles()


func _refresh_category_styles() -> void:
	for idx in _main_plaque_nodes.size():
		var plaque := _main_plaque_nodes[idx]
		var is_active := (idx == _current_section_idx)
		plaque.modulate = Color(1.08, 1.05, 0.96, 1.0) if is_active else Color(0.88, 0.92, 0.96, 0.88)
		plaque.pivot_offset = plaque.size * 0.5
		plaque.scale = Vector2(1.04, 1.04) if is_active else Vector2.ONE

	if not is_instance_valid(subcat_flow):
		return
	for ch in subcat_flow.get_children():
		ch.queue_free()
	var sec: Dictionary = CATEGORY_SECTIONS[_current_section_idx]
	for cat in sec["items"]:
		var cid: String = str(cat["id"])
		var active_sub: bool = (cid == _current_category)
		var btn := Button.new()
		btn.text = "%s %s" % [cat["icon"], cat["label"]]
		btn.add_theme_font_size_override("font_size", 12)
		var col: Color = cat.get("color", Color(0.2, 0.6, 0.9, 1))
		var st := StyleBoxFlat.new()
		st.set_corner_radius_all(10)
		st.content_margin_left = 10
		st.content_margin_right = 10
		st.content_margin_top = 4
		st.content_margin_bottom = 4
		if active_sub:
			st.bg_color = Color(0.99, 0.92, 0.84, 1.0)
			st.set_border_width_all(2)
			st.border_color = Color(0.76, 0.54, 0.22, 1.0)
			btn.add_theme_color_override("font_color", Color(0.16, 0.09, 0.05, 1.0))
		else:
			st.bg_color = Color(0.94, 0.84, 0.74, 0.97)
			st.set_border_width_all(1)
			st.border_color = Color(0.68, 0.48, 0.24, 0.92)
			btn.add_theme_color_override("font_color", Color(0.20, 0.12, 0.07, 1.0))
		btn.add_theme_stylebox_override("normal", st)
		btn.add_theme_stylebox_override("hover", st)
		btn.add_theme_stylebox_override("pressed", st)
		btn.pressed.connect(_select_category.bind(cid))
		subcat_flow.add_child(btn)


func _update_info_strip(title: String, detail: String) -> void:
	if is_instance_valid(info_title):
		info_title.text = title
	if is_instance_valid(info_detail):
		info_detail.text = detail


func _add_section_label(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color(0.20, 0.12, 0.07, 1))
	options_box.add_child(lbl)


func _create_responsive_grid() -> GridContainer:
	var grid := GridContainer.new()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var avail_w: float = options_scroll.size.x - 16.0 if options_scroll.size.x > 0 else 380.0
	grid.columns = clampi(int(avail_w / 168.0), 2, 3)
	options_box.add_child(grid)
	options_scroll.resized.connect(func() -> void:
		if is_instance_valid(grid):
			grid.columns = clampi(int((options_scroll.size.x - 16.0) / 168.0), 2, 3)
	)
	return grid


func _add_visual_swatch_row(palette: Array, draft_key: String, cat_id: String, show_names: bool = false) -> void:
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 12)
	for item in palette:
		var holder := VBoxContainer.new()
		holder.custom_minimum_size = Vector2(82, 0) if show_names else Vector2(48, 0)
		holder.alignment = BoxContainer.ALIGNMENT_CENTER
		holder.add_theme_constant_override("separation", 6)
		var swatch := Button.new()
		swatch.custom_minimum_size = Vector2(48, 42) if show_names else Vector2(44, 38)
		swatch.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		swatch.tooltip_text = item["name"]
		var is_cur: bool = _draft.get(draft_key, Color.WHITE) == item["color"]
		var sw_style := StyleBoxFlat.new()
		sw_style.bg_color = item["color"]
		sw_style.set_corner_radius_all(10)
		sw_style.set_border_width_all(3 if is_cur else 1)
		sw_style.border_color = Color(0.95, 0.74, 0.2, 1) if is_cur else Color(0.4, 0.45, 0.5, 0.6)
		swatch.add_theme_stylebox_override("normal", sw_style)
		swatch.add_theme_stylebox_override("hover", sw_style)
		swatch.add_theme_stylebox_override("pressed", sw_style)
		swatch.pressed.connect(func() -> void:
			_draft[draft_key] = item["color"]
			_refresh_3d_preview()
			_sticky_info_title = "Color: %s" % item["name"]
			_sticky_info_detail = "Aplicado en la vista previa 3D."
			status_label.text = ""
			_select_category(cat_id)
		)
		holder.add_child(swatch)
		if show_names:
			var nl := Label.new()
			nl.custom_minimum_size = Vector2(80, 0)
			nl.text = item["name"]
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nl.add_theme_font_size_override("font_size", 11)
			nl.add_theme_color_override("font_color", Color(0.18, 0.11, 0.07, 1))
			holder.add_child(nl)
		flow.add_child(holder)
	options_box.add_child(flow)


func _add_quick_buy_bar(entry: Dictionary, draft_key: String, cat_id: String) -> void:
	var buy_bar := HBoxContainer.new()
	buy_bar.add_theme_constant_override("separation", 8)
	var buy_btn := Button.new()
	buy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buy_btn.clip_text = true
	buy_btn.text = "Desbloquear (%d monedas)" % int(entry["price"])
	buy_btn.pressed.connect(func() -> void:
		if GameState.buy_item(entry["shop_id"], int(entry["price"])):
			_draft[draft_key] = int(entry["style"])
			_refresh_3d_preview()
			status_label.text = "¡%s desbloqueado y equipado!" % entry["name"]
			_select_category(cat_id)
		else:
			status_label.text = "Monedas insuficientes (%d necesarias)." % int(entry["price"])
	)
	buy_bar.add_child(buy_btn)
	options_box.add_child(buy_bar)


func _select_category(cat_id: String) -> void:
	var saved_scroll: int = options_scroll.scroll_vertical if _current_category == cat_id else 0
	var switched := _current_category != cat_id
	_current_category = cat_id
	for s_idx in CATEGORY_SECTIONS.size():
		for item in CATEGORY_SECTIONS[s_idx]["items"]:
			if str(item["id"]) == cat_id:
				_current_section_idx = s_idx
				if _sticky_info_title != "" and not switched:
					_update_info_strip(_sticky_info_title, _sticky_info_detail)
				else:
					_sticky_info_title = ""
					_sticky_info_detail = ""
					_update_info_strip("%s %s" % [item["icon"], item["label"]], "%s · Toca una ranura para probarla." % item["sub"])
				break
	_refresh_category_styles()
	_update_coins_badge()
	for child in options_box.get_children():
		child.queue_free()

	if switched:
		options_box.modulate.a = 0.25
		options_box.create_tween().tween_property(options_box, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE)

	match cat_id:
		"species":
			options_title.text = "SELECCIÓN DE ESPECIE Y CUERPO"
			_add_section_label("A. Personajes Humanos:")
			var cur_bt: String = str(_draft.get("body_type", "male"))
			var cur_sp: String = str(_draft.get("species_id", "human"))
			var hgrid := _create_responsive_grid()
			for entry in [
				{"bt": "male", "name": "Humano Masculino", "rarity": "Común", "thumb": "res://assets/thumbnails/humans/human_male.png"},
				{"bt": "female", "name": "Humana Femenina", "rarity": "Común", "thumb": "res://assets/thumbnails/humans/human_female.png"},
			]:
				var active: bool = (cur_sp == "human") and (cur_bt == entry["bt"])
				var hcard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				hcard.custom_minimum_size = Vector2(126, 152)
				hgrid.add_child(hcard)
				hcard.setup({
					"bt": entry["bt"],
					"name": entry["name"],
					"rarity": entry["rarity"],
					"price": 0,
					"thumb": entry["thumb"],
					"portrait_crop": true,
					"unlocked": true,
					"equipped": active,
				}, active)
				hcard.card_selected.connect(func(d: Dictionary) -> void:
					_draft["species_id"] = "human"
					_draft["body_type"] = str(d["bt"])
					_refresh_3d_preview()
					status_label.text = "Modelo activo: %s" % d["name"]
					_select_category("species")
				)

			_add_section_label("Complexión corporal:")
			var build_bar := PanelContainer.new()
			var bar_st := StyleBoxFlat.new()
			bar_st.bg_color = Color(0.97, 0.88, 0.78, 0.98)
			bar_st.set_corner_radius_all(8)
			bar_st.set_border_width_all(2)
			bar_st.border_color = Color(0.72, 0.52, 0.24, 0.96)
			bar_st.content_margin_left = 8
			bar_st.content_margin_right = 8
			bar_st.content_margin_top = 2
			bar_st.content_margin_bottom = 2
			build_bar.add_theme_stylebox_override("panel", bar_st)

			var build_row := HBoxContainer.new()
			build_row.add_theme_constant_override("separation", 8)
			var cur_build: int = int(_draft.get("body_build", 0))
			var arrow_st := StyleBoxFlat.new()
			arrow_st.bg_color = Color(0.92, 0.80, 0.68, 0.98)
			arrow_st.set_corner_radius_all(6)
			arrow_st.set_border_width_all(1)
			arrow_st.border_color = Color(0.68, 0.48, 0.22, 1.0)
			arrow_st.content_margin_left = 10
			arrow_st.content_margin_right = 10
			arrow_st.content_margin_top = 2
			arrow_st.content_margin_bottom = 2

			var prev_btn := Button.new()
			prev_btn.text = "◀"
			prev_btn.add_theme_stylebox_override("normal", arrow_st)
			prev_btn.add_theme_color_override("font_color", Color(0.20, 0.12, 0.07, 1.0))
			prev_btn.pressed.connect(func() -> void:
				var nb := (cur_build - 1 + BODY_BUILDS.size()) % BODY_BUILDS.size()
				_draft["body_build"] = nb
				_refresh_3d_preview()
				status_label.text = "Complexión: %s" % BODY_BUILDS[nb]
				_select_category("species")
			)
			var build_lbl := Label.new()
			build_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			build_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			build_lbl.text = BODY_BUILDS[cur_build].to_upper()
			build_lbl.add_theme_font_size_override("font_size", 13)
			build_lbl.add_theme_color_override("font_color", Color(0.18, 0.11, 0.06, 1.0))
			var next_btn := Button.new()
			next_btn.text = "▶"
			next_btn.add_theme_stylebox_override("normal", arrow_st)
			next_btn.add_theme_color_override("font_color", Color(0.20, 0.12, 0.07, 1.0))
			next_btn.pressed.connect(func() -> void:
				var nb := (cur_build + 1) % BODY_BUILDS.size()
				_draft["body_build"] = nb
				_refresh_3d_preview()
				status_label.text = "Complexión: %s" % BODY_BUILDS[nb]
				_select_category("species")
			)
			build_row.add_child(prev_btn)
			build_row.add_child(build_lbl)
			build_row.add_child(next_btn)
			build_bar.add_child(build_row)
			options_box.add_child(build_bar)

			_add_section_label("B. Animales Humanizados:")
			var agrid := _create_responsive_grid()
			var fox_active: bool = (cur_sp == "fox")
			var fox_card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
			fox_card.custom_minimum_size = Vector2(126, 158)
			agrid.add_child(fox_card)
			fox_card.setup({
				"sp": "fox",
				"name": "Zorro Aventurero",
				"rarity": "Épico",
				"price": 0,
				"thumb": "res://assets/thumbnails/animals/fox_adventurer.png",
				"portrait_crop": true,
				"unlocked": true,
				"equipped": fox_active,
			}, fox_active)
			fox_card.card_selected.connect(func(_d: Dictionary) -> void:
				_draft["species_id"] = "fox"
				_refresh_3d_preview()
				status_label.text = "Especie activa: Zorro Aventurero"
				_select_category("species")
			)
			for a_entry in [
				{"name": "Lobo Explorador", "rarity": "Raro", "note": "Próximamente"},
				{"name": "Gato Viajero", "rarity": "Poco común", "note": "Próximamente"},
				{"name": "Conejo Aventurero", "rarity": "Poco común", "note": "Próximamente"},
			]:
				var acard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				agrid.add_child(acard)
				acard.setup({
					"name": a_entry["name"],
					"rarity": a_entry["rarity"],
					"price": 0,
					"thumb": "",
					"unlocked": false,
					"equipped": false,
					"compat_note": a_entry["note"],
				}, false)

			_add_section_label("C. Criaturas Fantásticas:")
			var f_box := PanelContainer.new()
			var f_st := StyleBoxFlat.new()
			f_st.bg_color = Color(0.96, 0.88, 0.78, 0.96)
			f_st.set_corner_radius_all(8)
			f_st.set_border_width_all(1)
			f_st.border_color = Color(0.70, 0.50, 0.24, 0.9)
			f_st.content_margin_left = 10
			f_st.content_margin_right = 10
			f_st.content_margin_top = 8
			f_st.content_margin_bottom = 8
			f_box.add_theme_stylebox_override("panel", f_st)
			var f_lbl := Label.new()
			f_lbl.text = "✦ Dragones humanizados y Seres del bosque (Próximamente)."
			f_lbl.add_theme_font_size_override("font_size", 12)
			f_lbl.add_theme_color_override("font_color", Color(0.20, 0.12, 0.07, 1))
			f_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			f_box.add_child(f_lbl)
			options_box.add_child(f_box)
		"skin":
			options_title.text = "TONO DE PIEL"
			_add_section_label("Elige tu tono de piel:")
			_add_visual_swatch_row(SKIN_PALETTE, "skin_color", "skin", true)
		"hair":
			options_title.text = "CABELLO Y PELAJE"
			if str(_draft.get("species_id", "human")) == "fox":
				_add_section_label("Color de pelaje del Zorro:")
				_add_visual_swatch_row([
					{"name": "Zorro Clásico", "color": Color(0.86, 0.39, 0.14, 1.0)},
					{"name": "Zorro Ártico", "color": Color(0.88, 0.90, 0.94, 1.0)},
					{"name": "Zorro Dorado", "color": Color(0.88, 0.64, 0.22, 1.0)},
					{"name": "Zorro Sombrío", "color": Color(0.28, 0.24, 0.26, 1.0)},
					{"name": "Zorro Místico", "color": Color(0.55, 0.34, 0.72, 1.0)},
				], "skin_color", "hair", true)
				var info_f := Label.new()
				info_f.text = "Los peinados humanos no se aplican sobre las orejas del zorro."
				info_f.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				options_box.add_child(info_f)
				return
			_add_section_label("Peinado:")
			var cur_hair: int = int(_draft.get("hair_style", 0))
			var grid := _create_responsive_grid()
			for entry in HAIR_CATALOG:
				var st_id: int = int(entry["style"])
				var card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				grid.add_child(card)
				card.setup({
					"style": st_id,
					"name": entry["name"],
					"rarity": entry["rarity"],
					"price": 0,
					"thumb": entry["thumb"],
					"unlocked": true,
					"equipped": cur_hair == st_id,
				}, cur_hair == st_id)
				card.card_selected.connect(func(d: Dictionary) -> void:
					_draft["hair_style"] = int(d["style"])
					_refresh_3d_preview()
					_sticky_info_title = "Cabello: %s" % d["name"]
					_sticky_info_detail = "%s · Equipado en tu aventurero." % d["rarity"]
					status_label.text = ""
					_select_category("hair")
				)
			_add_section_label("Color de cabello:")
			_add_visual_swatch_row(HAIR_COLORS, "hair_color", "hair", true)
		"face":
			options_title.text = "ROSTRO, GAFAS Y ANTIFACES"
			var is_fox: bool = str(_draft.get("species_id", "human")) == "fox"
			var cur_face_acc: int = int(_draft.get("face_acc_id", 0))
			if cur_face_acc == 0 and bool(_draft.get("glasses_enabled", false)):
				cur_face_acc = 1

			_add_section_label("Gafas y Antifaces (Adaptados a especie):")
			var fa_grid := _create_responsive_grid()
			for fi in [
				{"fa": 0, "name": "Sin Gafas", "rarity": "Común", "thumb": "res://assets/thumbnails/accessories/acc_0.png"},
				{"fa": 1, "name": "Gafas Aventura", "rarity": "Poco común", "thumb": "res://assets/thumbnails/face/face_glasses.png"},
				{"fa": 2, "name": "Gafas de Sol", "rarity": "Raro", "thumb": "res://assets/thumbnails/face/face_shades.png"},
				{"fa": 3, "name": "Antifaz Héroe", "rarity": "Épico", "thumb": "res://assets/thumbnails/face/face_mask.png"},
			]:
				var active_fa: bool = (cur_face_acc == int(fi["fa"]))
				var fcard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				fa_grid.add_child(fcard)
				fcard.setup({
					"fa": fi["fa"],
					"name": fi["name"],
					"rarity": fi["rarity"],
					"price": 0,
					"thumb": fi["thumb"],
					"unlocked": true,
					"equipped": active_fa,
				}, active_fa)
				fcard.card_selected.connect(func(d: Dictionary) -> void:
					var fid: int = int(d["fa"])
					_draft["face_acc_id"] = fid
					_draft["glasses_enabled"] = (fid == 1)
					_refresh_3d_preview()
					status_label.text = "Rostro: %s" % d["name"]
					_select_category("face")
				)

			_add_section_label("Expresiones faciales:")
			if is_fox:
				var fox_note := Label.new()
				fox_note.text = "El Zorro Aventurero conserva su rostro animal y ojos ámbar propios."
				fox_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				options_box.add_child(fox_note)
			else:
				var cur_expr: int = int(_draft.get("face_expression", 0))
				var grid := _create_responsive_grid()
				for ei in [
					{"expr": 0, "name": "Alegre", "rarity": "Común", "thumb": "res://assets/thumbnails/face/face_0.png"},
					{"expr": 1, "name": "Concentrado", "rarity": "Común", "thumb": "res://assets/thumbnails/face/face_1.png"},
					{"expr": 2, "name": "Sorprendido", "rarity": "Poco común", "thumb": "res://assets/thumbnails/face/face_2.png"},
					{"expr": 3, "name": "Guiño Pícaro", "rarity": "Poco común", "thumb": "res://assets/thumbnails/face/face_3.png"},
					{"expr": 4, "name": "Radiante", "rarity": "Raro", "thumb": "res://assets/thumbnails/face/face_4.png"},
					{"expr": 5, "name": "Valiente Épico", "rarity": "Épico", "thumb": "res://assets/thumbnails/face/face_5.png"},
				]:
					var e_active: bool = (cur_expr == int(ei["expr"]))
					var card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
					grid.add_child(card)
					card.setup({
						"expr": ei["expr"],
						"name": ei["name"],
						"rarity": ei["rarity"],
						"price": 0,
						"thumb": ei["thumb"],
						"unlocked": true,
						"equipped": e_active,
					}, e_active)
					card.card_selected.connect(func(d: Dictionary) -> void:
						_draft["face_expression"] = int(d["expr"])
						_refresh_3d_preview()
						status_label.text = "Expresión: %s" % d["name"]
						_select_category("face")
					)
		"suit":
			options_title.text = "CAMISETAS Y CHAQUETAS (%d Monedas)" % GameState.coins
			var cur_top: int = int(_draft.get("top_style", 0))
			if _selected_top_preview < 0:
				_selected_top_preview = cur_top
			for entry in TOP_CATALOG:
				if int(entry["style"]) == _selected_top_preview and entry["shop_id"] != "" and not GameState.is_item_unlocked(entry["shop_id"]):
					_add_quick_buy_bar(entry, "top_style", "suit")
					break
			var grid := _create_responsive_grid()
			for entry in TOP_CATALOG:
				var st_id: int = int(entry["style"])
				var shop_id: String = str(entry["shop_id"])
				var unlocked: bool = shop_id == "" or GameState.is_item_unlocked(shop_id)
				var card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				grid.add_child(card)
				card.setup({
					"style": st_id,
					"name": entry["name"],
					"rarity": entry["rarity"],
					"price": entry["price"],
					"shop_id": shop_id,
					"default_color": entry["default_color"],
					"thumb": entry["thumb"],
					"unlocked": unlocked,
					"equipped": unlocked and cur_top == st_id,
				}, _selected_top_preview == st_id)
				card.card_selected.connect(func(d: Dictionary) -> void:
					_selected_top_preview = int(d["style"])
					_draft["top_style"] = _selected_top_preview
					if d.has("default_color"):
						_draft["suit_color"] = d["default_color"]
					_refresh_3d_preview()
					status_label.text = ("Prenda: %s" % d["name"]) if bool(d["unlocked"]) else ("Vista previa bloqueada: %s (%d monedas)" % [d["name"], int(d["price"])])
					_select_category("suit")
				)
			_add_section_label("Color:")
			_add_visual_swatch_row(SUIT_PALETTE, "suit_color", "suit", true)
		"pants":
			options_title.text = "PANTALONES, FALDAS Y VESTIDOS"
			var cur_pants: int = int(_draft.get("pants_style", 0))
			var grid := _create_responsive_grid()
			for entry in PANTS_CATALOG:
				var st_id: int = int(entry["style"])
				var card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				grid.add_child(card)
				card.setup({
					"style": st_id,
					"name": entry["name"],
					"rarity": entry["rarity"],
					"price": 0,
					"default_color": entry["default_color"],
					"thumb": entry["thumb"],
					"unlocked": true,
					"equipped": cur_pants == st_id,
				}, cur_pants == st_id)
				card.card_selected.connect(func(d: Dictionary) -> void:
					_draft["pants_style"] = int(d["style"])
					if d.has("default_color"):
						_draft["pants_color"] = d["default_color"]
					_refresh_3d_preview()
					status_label.text = "Prenda: %s" % d["name"]
					_select_category("pants")
				)
			_add_section_label("Color:")
			_add_visual_swatch_row(PANTS_PALETTE, "pants_color", "pants", true)
		"shoes":
			options_title.text = "CALZADO"
			var cur_shoes: int = int(_draft.get("boots_style", 0))
			var grid := _create_responsive_grid()
			for entry in SHOES_CATALOG:
				var st_id: int = int(entry["style"])
				var card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				grid.add_child(card)
				card.setup({
					"style": st_id,
					"name": entry["name"],
					"rarity": entry["rarity"],
					"price": 0,
					"default_color": entry["default_color"],
					"thumb": entry["thumb"],
					"unlocked": true,
					"equipped": cur_shoes == st_id,
				}, cur_shoes == st_id)
				card.card_selected.connect(func(d: Dictionary) -> void:
					_draft["boots_style"] = int(d["style"])
					if d.has("default_color"):
						_draft["boots_color"] = d["default_color"]
					_refresh_3d_preview()
					status_label.text = "Calzado: %s" % d["name"]
					_select_category("shoes")
				)
			_add_section_label("Color:")
			_add_visual_swatch_row(BOOTS_PALETTE, "boots_color", "shoes", true)
		"accent":
			options_title.text = "DETALLES Y ACENTOS"
			_add_section_label("Color de detalles dorados / acentos:")
			_add_visual_swatch_row(ACCENT_PALETTE, "visor_color", "accent", true)
		"backpack":
			options_title.text = "MOCHILAS 3D (%d Monedas)" % GameState.coins
			var cur_bp: int = int(_draft.get("backpack_style", 0)) if bool(_draft.get("backpack_enabled", true)) else 0
			if _selected_bp_preview < 0:
				_selected_bp_preview = cur_bp

			# Si la mochila previsualizada está bloqueada, mostrar barra de compra rápida
			for entry in BACKPACK_CATALOG:
				if int(entry["style"]) == _selected_bp_preview and entry["shop_id"] != "" and not GameState.is_item_unlocked(entry["shop_id"]):
					var buy_bar := HBoxContainer.new()
					buy_bar.add_theme_constant_override("separation", 8)
					var buy_btn := Button.new()
					buy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					buy_btn.text = "Desbloquear %s (%d monedas)" % [entry["name"], int(entry["price"])]
					buy_btn.pressed.connect(func() -> void:
						if GameState.buy_item(entry["shop_id"], int(entry["price"])):
							_draft["backpack_style"] = int(entry["style"])
							_draft["backpack_enabled"] = true
							_refresh_3d_preview()
							status_label.text = "¡Mochila %s desbloqueada y equipada!" % entry["name"]
							_select_category("backpack")
						else:
							status_label.text = "Monedas insuficientes (%d necesarias)." % int(entry["price"])
					)
					buy_bar.add_child(buy_btn)
					options_box.add_child(buy_bar)
					break

			var grid := _create_responsive_grid()

			for entry in BACKPACK_CATALOG:
				var st_id: int = int(entry["style"])
				var shop_id: String = str(entry["shop_id"])
				var unlocked: bool = shop_id == "" or GameState.is_item_unlocked(shop_id)
				var equipped: bool = unlocked and (cur_bp == st_id)
				var is_selected: bool = (_selected_bp_preview == st_id)

				var card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				grid.add_child(card)
				card.setup({
					"style": st_id,
					"name": entry["name"],
					"rarity": entry["rarity"],
					"price": entry["price"],
					"shop_id": shop_id,
					"thumb": entry["thumb"],
					"unlocked": unlocked,
					"equipped": equipped,
				}, is_selected)
				card.card_selected.connect(func(d: Dictionary) -> void:
					var chosen_style: int = int(d["style"])
					_selected_bp_preview = chosen_style
					_draft["backpack_style"] = chosen_style
					_draft["backpack_enabled"] = chosen_style > 0
					_refresh_3d_preview()
					if bool(d["unlocked"]):
						status_label.text = "Equipada: %s" % d["name"]
					else:
						status_label.text = "Vista previa bloqueada: %s (%d monedas)" % [d["name"], int(d["price"])]
					_select_category("backpack")
				)

			_add_section_label("Color de mochila:")
			var swatch_row := HBoxContainer.new()
			swatch_row.add_theme_constant_override("separation", 8)
			for item in BACKPACK_COLORS:
				var swatch := Button.new()
				swatch.custom_minimum_size = Vector2(40, 36)
				swatch.tooltip_text = item["name"]
				var sw_style := StyleBoxFlat.new()
				sw_style.bg_color = item["color"]
				sw_style.set_corner_radius_all(10)
				sw_style.set_border_width_all(3 if _draft.get("backpack_color", Color.WHITE) == item["color"] else 1)
				sw_style.border_color = Color(0.95, 0.74, 0.2, 1) if _draft.get("backpack_color", Color.WHITE) == item["color"] else Color(0.4, 0.45, 0.5, 0.6)
				swatch.add_theme_stylebox_override("normal", sw_style)
				swatch.add_theme_stylebox_override("hover", sw_style)
				swatch.add_theme_stylebox_override("pressed", sw_style)
				swatch.pressed.connect(func() -> void:
					_draft["backpack_color"] = item["color"]
					_refresh_3d_preview()
					_select_category("backpack")
				)
				swatch_row.add_child(swatch)
			options_box.add_child(swatch_row)

			_add_section_label("Capas y Alas:")
			var cur_bex: int = int(_draft.get("back_extra_id", 0))
			var bex_grid := _create_responsive_grid()
			for bi in [
				{"id": 0, "name": "Sin Capa/Alas", "rarity": "Común", "thumb": "res://assets/thumbnails/accessories/acc_0.png"},
				{"id": 1, "name": "Capa Aventurero", "rarity": "Raro", "thumb": "res://assets/thumbnails/back/back_cape.png"},
				{"id": 2, "name": "Alas Doradas", "rarity": "Legendario", "thumb": "res://assets/thumbnails/back/back_wings.png"},
			]:
				var bex_active: bool = (cur_bex == int(bi["id"]))
				var bcard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				bex_grid.add_child(bcard)
				bcard.setup({
					"id": bi["id"],
					"name": bi["name"],
					"rarity": bi["rarity"],
					"price": 0,
					"thumb": bi["thumb"],
					"unlocked": true,
					"equipped": bex_active,
				}, bex_active)
				bcard.card_selected.connect(func(d: Dictionary) -> void:
					_draft["back_extra_id"] = int(d["id"])
					_refresh_3d_preview()
					status_label.text = "Espalda: %s" % d["name"]
					_select_category("backpack")
				)
		"head":
			options_title.text = "CABEZA (%d Monedas)" % GameState.coins
			var is_fox: bool = str(_draft.get("species_id", "human")) == "fox"
			var cur_acc: int = int(_draft.get("accessory_id", 0))
			if _selected_acc_preview < 0:
				_selected_acc_preview = cur_acc
			for entry in ACCESSORY_CATALOG:
				if int(entry["style"]) == _selected_acc_preview and entry["shop_id"] != "" and not GameState.is_item_unlocked(entry["shop_id"]):
					_add_quick_buy_bar(entry, "accessory_id", "head")
					break

			var head_items := [
				{"style": 0, "name": "Sin Sombrero", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/accessories/acc_0.png", "fox_ok": true},
				{"style": 1, "name": "Gorra Deportiva", "rarity": "Común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/accessories/acc_1.png", "fox_ok": true},
				{"style": 2, "name": "Sombrero Explorador", "rarity": "Común", "price": 45, "shop_id": "acc_hat", "thumb": "res://assets/thumbnails/accessories/acc_2.png", "fox_ok": true},
				{"style": 3, "name": "Corona Dorada", "rarity": "Legendario", "price": 180, "shop_id": "acc_crown", "thumb": "res://assets/thumbnails/accessories/acc_3.png", "fox_ok": true},
				{"style": 4, "name": "Casco Aventura", "rarity": "Raro", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/head/head_helmet.png", "fox_ok": false},
				{"style": 5, "name": "Bandana Explorador", "rarity": "Poco común", "price": 0, "shop_id": "", "thumb": "res://assets/thumbnails/head/head_bandana.png", "fox_ok": false},
			]
			var hgrid := _create_responsive_grid()
			for entry in head_items:
				var st_id: int = int(entry["style"])
				var shop_id: String = str(entry["shop_id"])
				var unlocked: bool = shop_id == "" or GameState.is_item_unlocked(shop_id)
				var compat: bool = (not is_fox) or bool(entry["fox_ok"])
				var card := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				hgrid.add_child(card)
				card.setup({
					"style": st_id,
					"name": entry["name"],
					"rarity": entry["rarity"],
					"price": entry["price"],
					"shop_id": shop_id,
					"thumb": entry["thumb"],
					"unlocked": unlocked,
					"equipped": compat and unlocked and cur_acc == st_id,
					"compat_note": "" if compat else "Solo Humanos",
				}, compat and _selected_acc_preview == st_id)
				if compat:
					card.card_selected.connect(func(d: Dictionary) -> void:
						_selected_acc_preview = int(d["style"])
						_draft["accessory_id"] = _selected_acc_preview
						_refresh_3d_preview()
						status_label.text = ("Cabeza: %s" % d["name"]) if bool(d["unlocked"]) else ("Vista previa bloqueada: %s (%d monedas)" % [d["name"], int(d["price"])])
						_select_category("head")
					)
		"neck":
			options_title.text = "CUELLO"
			var cur_neck: int = int(_draft.get("neck_id", 0))
			var ngrid := _create_responsive_grid()
			for ni in [
				{"id": 0, "name": "Sin Accesorio", "rarity": "Común", "thumb": "res://assets/thumbnails/accessories/acc_0.png"},
				{"id": 1, "name": "Bufanda Dorada", "rarity": "Poco común", "thumb": "res://assets/thumbnails/accessories/acc_scarf.png"},
				{"id": 2, "name": "Medallón Dorado", "rarity": "Raro", "thumb": "res://assets/thumbnails/neck/neck_medallion.png"},
				{"id": 3, "name": "Pañuelo Aventurero", "rarity": "Común", "thumb": "res://assets/thumbnails/neck/neck_bandana.png"},
			]:
				var n_active: bool = (cur_neck == int(ni["id"]))
				var ncard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				ngrid.add_child(ncard)
				ncard.setup({
					"id": ni["id"],
					"name": ni["name"],
					"rarity": ni["rarity"],
					"price": 0,
					"thumb": ni["thumb"],
					"unlocked": true,
					"equipped": n_active,
				}, n_active)
				ncard.card_selected.connect(func(d: Dictionary) -> void:
					var nid: int = int(d["id"])
					_draft["neck_id"] = nid
					_draft["scarf_enabled"] = (nid == 1)
					_refresh_3d_preview()
					status_label.text = "Cuello: %s" % d["name"]
					_select_category("neck")
				)
		"hands":
			options_title.text = "BRAZOS Y MANOS"
			var cur_hands: int = int(_draft.get("hands_id", 0))
			var hgrid := _create_responsive_grid()
			for hi in [
				{"id": 0, "name": "Sin Accesorio", "rarity": "Común", "thumb": "res://assets/thumbnails/accessories/acc_0.png"},
				{"id": 1, "name": "Guantes Aventura", "rarity": "Común", "thumb": "res://assets/thumbnails/accessories/acc_gloves.png"},
				{"id": 2, "name": "Brazaletes Cuero", "rarity": "Poco común", "thumb": "res://assets/thumbnails/hands/hands_bracer.png"},
				{"id": 3, "name": "Reloj Explorador", "rarity": "Raro", "thumb": "res://assets/thumbnails/hands/hands_watch.png"},
			]:
				var h_active: bool = (cur_hands == int(hi["id"]))
				var hcard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				hgrid.add_child(hcard)
				hcard.setup({
					"id": hi["id"],
					"name": hi["name"],
					"rarity": hi["rarity"],
					"price": 0,
					"thumb": hi["thumb"],
					"unlocked": true,
					"equipped": h_active,
				}, h_active)
				hcard.card_selected.connect(func(d: Dictionary) -> void:
					var hid: int = int(d["id"])
					_draft["hands_id"] = hid
					_draft["gloves_enabled"] = (hid == 1)
					_refresh_3d_preview()
					status_label.text = "Brazos/Manos: %s" % d["name"]
					_select_category("hands")
				)
		"waist":
			options_title.text = "CINTURA"
			var cur_waist: int = int(_draft.get("waist_id", 0))
			var wgrid := _create_responsive_grid()
			for wi in [
				{"id": 0, "name": "Cinturón Base", "rarity": "Común", "thumb": "res://assets/thumbnails/accessories/acc_0.png"},
				{"id": 1, "name": "Riñonera Explorador", "rarity": "Poco común", "thumb": "res://assets/thumbnails/waist/waist_pouch.png"},
				{"id": 2, "name": "Bolsa Herramientas", "rarity": "Raro", "thumb": "res://assets/thumbnails/waist/waist_toolbelt.png"},
			]:
				var w_active: bool = (cur_waist == int(wi["id"]))
				var wcard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				wgrid.add_child(wcard)
				wcard.setup({
					"id": wi["id"],
					"name": wi["name"],
					"rarity": wi["rarity"],
					"price": 0,
					"thumb": wi["thumb"],
					"unlocked": true,
					"equipped": w_active,
				}, w_active)
				wcard.card_selected.connect(func(d: Dictionary) -> void:
					_draft["waist_id"] = int(d["id"])
					_refresh_3d_preview()
					status_label.text = "Cintura: %s" % d["name"]
					_select_category("waist")
				)
		"pets":
			options_title.text = "MASCOTAS Y COMPAÑEROS"
			var cur_pet: int = int(_draft.get("pet_id", 0))
			var pet_grid := _create_responsive_grid()
			for pi in [
				{"id": 0, "name": "Sin Mascota", "rarity": "Común", "thumb": "res://assets/thumbnails/accessories/acc_0.png"},
				{"id": 1, "name": "Orbe Mágico", "rarity": "Épico", "thumb": "res://assets/thumbnails/pets/pet_orb.png"},
			]:
				var p_active: bool = (cur_pet == int(pi["id"]))
				var pcard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				pet_grid.add_child(pcard)
				pcard.setup({
					"id": pi["id"],
					"name": pi["name"],
					"rarity": pi["rarity"],
					"price": 0,
					"thumb": pi["thumb"],
					"unlocked": true,
					"equipped": p_active,
				}, p_active)
				pcard.card_selected.connect(func(d: Dictionary) -> void:
					_draft["pet_id"] = int(d["id"])
					_refresh_3d_preview()
					status_label.text = "Mascota: %s" % d["name"]
					_select_category("pets")
				)
		"profession":
			options_title.text = "PROFESIONES"
			var cur_prof: String = str(_draft.get("profession_id", "AVENTURERO"))
			var cur_info: Dictionary = ProfessionCatalog.get_info(cur_prof)
			var prof_pad := MarginContainer.new()
			prof_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			prof_pad.add_theme_constant_override("margin_left", 6)
			prof_pad.add_theme_constant_override("margin_right", 6)
			var prof_col := VBoxContainer.new()
			prof_col.add_theme_constant_override("separation", 6)

			var summary := Label.new()
			summary.text = "Activa: %s %s (Niv. %d)\n%s\n%s" % [
				cur_info["icon"],
				cur_info["name"],
				GameState.get_profession_level(cur_prof),
				cur_info["ability"],
				cur_info["balance"],
			]
			summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			prof_col.add_child(summary)

			var uniform_btn := Button.new()
			uniform_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			uniform_btn.text = "Restaurar Atuendo de %s" % cur_info["name"]
			uniform_btn.pressed.connect(func() -> void:
				_apply_profession_outfit(cur_info)
				status_label.text = "Atuendo completo de %s equipado." % cur_info["name"]
			)
			prof_col.add_child(uniform_btn)

			var spec_lbl := Label.new()
			spec_lbl.text = "Elegir especialidad:"
			spec_lbl.add_theme_font_size_override("font_size", 15)
			spec_lbl.add_theme_color_override("font_color", Color(0.20, 0.12, 0.07, 1))
			prof_col.add_child(spec_lbl)

			prof_pad.add_child(prof_col)
			options_box.add_child(prof_pad)
			var pgrid := _create_responsive_grid()
			for pid in ProfessionCatalog.PROFESSIONS:
				var pinfo: Dictionary = ProfessionCatalog.PROFESSIONS[pid]
				var bp_id: int = clampi(int(pinfo["uniform_backpack"]), 1, 7)
				var pcard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				pgrid.add_child(pcard)
				pcard.setup({
					"pid": pid,
					"name": "%s %s" % [pinfo["icon"], pinfo["name"]],
					"rarity": "Común",
					"price": 0,
					"thumb": "res://assets/thumbnails/backpacks/bp_%d.png" % bp_id,
					"unlocked": true,
					"equipped": cur_prof == pid,
				}, cur_prof == pid)
				pcard.card_selected.connect(func(d: Dictionary) -> void:
					var chosen_pid: String = str(d["pid"])
					_draft["profession_id"] = chosen_pid
					var info: Dictionary = ProfessionCatalog.get_info(chosen_pid)
					_apply_profession_outfit(info)
					status_label.text = "¡Profesión %s y atuendo completo equipados!" % info["name"]
					_select_category("profession")
				)
		"shop":
			options_title.text = "TIENDA (%d Monedas)" % GameState.coins
			_add_section_label("Filtrar por rareza:")
			var filter_opt := OptionButton.new()
			for i in range(ShopCatalog.RARITIES.size()):
				filter_opt.add_item(ShopCatalog.RARITIES[i], i)
				if ShopCatalog.RARITIES[i] == _shop_rarity_filter:
					filter_opt.selected = i
			filter_opt.item_selected.connect(func(idx: int) -> void:
				_shop_rarity_filter = ShopCatalog.RARITIES[idx]
				_select_category("shop")
			)
			options_box.add_child(filter_opt)

			# Barra de compra si hay un artículo seleccionado
			if _selected_shop_id != "":
				for item in ShopCatalog.ITEMS:
					if item["id"] == _selected_shop_id:
						var bar := HBoxContainer.new()
						bar.add_theme_constant_override("separation", 8)
						var desc := Label.new()
						desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
						desc.text = "%s: %s" % [item["name"], item["description"]]
						bar.add_child(desc)
						if not GameState.is_item_unlocked(item["id"]):
							var bbtn := Button.new()
							bbtn.text = "Comprar (%d)" % int(item["price"])
							bbtn.pressed.connect(func() -> void:
								if GameState.buy_item(item["id"], int(item["price"])):
									for k in item["patch"]:
										_draft[k] = item["patch"][k]
									_refresh_3d_preview()
									status_label.text = "¡Compraste %s!" % item["name"]
									_select_category("shop")
								else:
									status_label.text = "Monedas insuficientes."
							)
							bar.add_child(bbtn)
						options_box.add_child(bar)
						break

			var sgrid := _create_responsive_grid()
			for item in ShopCatalog.ITEMS:
				if _shop_rarity_filter != "Todas" and item["rarity"] != _shop_rarity_filter:
					continue
				var unlocked: bool = GameState.is_item_unlocked(item["id"])
				var scard := CATALOG_CARD_SCENE.instantiate() as CatalogItemCard
				sgrid.add_child(scard)
				scard.setup({
					"id": item["id"],
					"name": item["name"],
					"rarity": item["rarity"],
					"price": item["price"],
					"thumb": item.get("thumb", ""),
					"unlocked": unlocked,
					"equipped": false,
					"patch": item["patch"],
				}, _selected_shop_id == item["id"])
				scard.card_selected.connect(func(d: Dictionary) -> void:
					_selected_shop_id = str(d["id"])
					var patch: Dictionary = d.get("patch", {})
					for k in patch:
						_draft[k] = patch[k]
					_refresh_3d_preview()
					status_label.text = ("Probando %s" % d["name"]) if not bool(d["unlocked"]) else ("Equipado: %s" % d["name"])
					_select_category("shop")
				)
		_:
			options_title.text = "PRÓXIMA FASE"
			var info := Label.new()
			info.text = "Esta categoría se habilitará en las siguientes fases."
			info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			options_box.add_child(info)

	var end_pad := Control.new()
	end_pad.custom_minimum_size = Vector2(0, 8)
	options_box.add_child(end_pad)

	if saved_scroll > 0:
		options_scroll.set_deferred("scroll_vertical", saved_scroll)


func _apply_profession_outfit(pinfo: Dictionary) -> void:
	var outfit: Dictionary = pinfo.get("outfit", {})
	for k in outfit:
		_draft[k] = outfit[k]
	_refresh_3d_preview()


func _refresh_3d_preview() -> void:
	preview_stage.apply_preview_data(_draft)


func _on_preview_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			preview_stage.adjust_zoom(-0.25)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			preview_stage.adjust_zoom(0.25)
	elif event is InputEventMouseMotion and _dragging:
		preview_stage.rotate_character((event as InputEventMouseMotion).relative.x * 0.012)
	elif event is InputEventScreenDrag:
		preview_stage.rotate_character((event as InputEventScreenDrag).relative.x * 0.012)


func _on_rotate_left_pressed() -> void:
	preview_stage.rotate_character(-0.5)


func _on_rotate_right_pressed() -> void:
	preview_stage.rotate_character(0.5)


func _on_zoom_in_pressed() -> void:
	preview_stage.adjust_zoom(-0.3)


func _on_zoom_out_pressed() -> void:
	preview_stage.adjust_zoom(0.3)


func _on_anim_idle_pressed() -> void:
	preview_stage.play_animation("idle")


func _on_anim_walk_pressed() -> void:
	preview_stage.play_animation("walk")


func _on_anim_celebrate_pressed() -> void:
	preview_stage.play_animation("celebrate")


func _on_reset_button_pressed() -> void:
	_load_draft_from_state()
	preview_stage.reset_camera()
	_refresh_3d_preview()
	status_label.text = "Cambios restablecidos."


func _on_save_button_pressed() -> void:
	var chosen_bp: int = int(_draft.get("backpack_style", 0))
	for entry in BACKPACK_CATALOG:
		if int(entry["style"]) == chosen_bp and entry["shop_id"] != "" and not GameState.is_item_unlocked(entry["shop_id"]):
			status_label.text = "Desbloquea '%s' antes de guardarla." % entry["name"]
			return

	GameState.species_id = _draft["species_id"]
	GameState.body_type = _draft["body_type"]
	GameState.body_build = _draft["body_build"]
	GameState.skin_color = _draft["skin_color"]
	GameState.hair_style = _draft["hair_style"]
	GameState.hair_color = _draft["hair_color"]
	GameState.face_expression = _draft["face_expression"]
	GameState.glasses_enabled = _draft["glasses_enabled"]
	GameState.face_acc_id = _draft["face_acc_id"]
	GameState.neck_id = _draft["neck_id"]
	GameState.hands_id = _draft["hands_id"]
	GameState.waist_id = _draft["waist_id"]
	GameState.back_extra_id = _draft["back_extra_id"]
	GameState.pet_id = _draft["pet_id"]
	GameState.suit_color = _draft["suit_color"]
	GameState.top_style = _draft["top_style"]
	GameState.pants_color = _draft["pants_color"]
	GameState.pants_style = _draft["pants_style"]
	GameState.boots_color = _draft["boots_color"]
	GameState.boots_style = _draft["boots_style"]
	GameState.visor_color = _draft["visor_color"]
	GameState.accessory_id = _draft["accessory_id"]
	GameState.scarf_enabled = _draft["scarf_enabled"]
	GameState.gloves_enabled = _draft["gloves_enabled"]
	GameState.backpack_enabled = _draft["backpack_enabled"]
	GameState.backpack_style = _draft["backpack_style"]
	GameState.backpack_color = _draft["backpack_color"]
	GameState.profession_id = _draft["profession_id"]
	MissionManager.selected_role = ProfessionCatalog.get_info(GameState.profession_id)["name"]
	GameState.save_data()
	_update_coins_badge()
	_show_toast("✨ ¡Apariencia guardada con éxito!", Color(0.18, 0.76, 0.42, 1.0))


func _show_toast(msg: String, tint: Color) -> void:
	status_label.text = msg
	status_label.add_theme_color_override("font_color", tint.lightened(0.65))
	status_label.modulate = Color(1, 1, 1, 0.3)
	var tw := create_tween()
	tw.tween_property(status_label, "modulate:a", 1.0, 0.2)


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
