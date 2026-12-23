class_name CatalogItemCard
extends PanelContainer
## Tarjeta visual reutilizable para catálogos de personalización y tienda.

signal card_selected(item_data: Dictionary)

const RARITY_COLORS := {
	"Común": Color(0.55, 0.62, 0.70, 1.0),
	"Poco común": Color(0.22, 0.66, 0.40, 1.0),
	"Raro": Color(0.18, 0.56, 0.90, 1.0),
	"Épico": Color(0.56, 0.34, 0.82, 1.0),
	"Legendario": Color(0.90, 0.66, 0.14, 1.0),
}

@onready var rarity_badge: PanelContainer = $VBox/TopRow/RarityBadge
@onready var rarity_label: Label = $VBox/TopRow/RarityBadge/RarityLabel
@onready var thumb_frame: PanelContainer = $VBox/ThumbFrame
@onready var thumb_rect: TextureRect = $VBox/ThumbFrame/ThumbRect
@onready var name_label: Label = $VBox/NameLabel
@onready var status_label: Label = $VBox/StatusLabel

var _item_data: Dictionary = {}
var _is_selected: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	gui_input.connect(_on_gui_input)
	if not _item_data.is_empty():
		_refresh_ui()


func setup(data: Dictionary, selected: bool) -> void:
	_item_data = data
	_is_selected = selected
	if is_node_ready():
		_refresh_ui()


func _refresh_ui() -> void:
	var data := _item_data
	var selected := _is_selected

	var item_name: String = str(data.get("name", "Artículo"))
	var rarity: String = str(data.get("rarity", "Común"))
	var unlocked: bool = bool(data.get("unlocked", true))
	var equipped: bool = bool(data.get("equipped", false))
	var price: int = int(data.get("price", 0))
	var thumb_path: String = str(data.get("thumb", ""))
	var compat_note: String = str(data.get("compat_note", ""))

	name_label.text = item_name
	rarity_label.text = rarity.to_upper()

	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = RARITY_COLORS.get(rarity, RARITY_COLORS["Común"])
	badge_style.set_corner_radius_all(8)
	badge_style.content_margin_left = 7
	badge_style.content_margin_right = 7
	badge_style.content_margin_top = 2
	badge_style.content_margin_bottom = 2
	rarity_badge.add_theme_stylebox_override("panel", badge_style)

	if thumb_path != "" and ResourceLoader.exists(thumb_path):
		thumb_rect.texture = load(thumb_path) as Texture2D
		thumb_rect.modulate = Color(1, 1, 1, 1) if (unlocked and compat_note == "") else Color(0.75, 0.78, 0.84, 0.88)
	else:
		thumb_rect.texture = null

	if compat_note != "":
		status_label.text = compat_note
		status_label.add_theme_color_override("font_color", Color(0.55, 0.58, 0.65, 1.0))
	elif equipped:
		status_label.text = "EQUIPADO"
		status_label.add_theme_color_override("font_color", Color(0.16, 0.58, 0.34, 1.0))
	elif unlocked:
		status_label.text = "DISPONIBLE"
		status_label.add_theme_color_override("font_color", Color(0.16, 0.48, 0.78, 1.0))
	else:
		status_label.text = "BLOQ. · %d" % price
		status_label.add_theme_color_override("font_color", Color(0.78, 0.50, 0.10, 1.0))

	_apply_card_style(selected, equipped, rarity)
	if selected:
		pivot_offset = size * 0.5
		scale = Vector2(0.96, 0.96)
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _apply_card_style(selected: bool, equipped: bool, rarity: String = "Común") -> void:
	var rarity_col: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["Común"])
	var card_style := StyleBoxFlat.new()
	card_style.set_corner_radius_all(14)
	card_style.shadow_color = Color(0.10, 0.22, 0.36, 0.12)
	card_style.shadow_size = 6
	card_style.shadow_offset = Vector2(0, 3)
	card_style.content_margin_left = 8
	card_style.content_margin_right = 8
	card_style.content_margin_top = 8
	card_style.content_margin_bottom = 8

	if selected:
		card_style.bg_color = Color(0.93, 0.97, 1.0, 1.0)
		card_style.set_border_width_all(3)
		card_style.border_color = Color(0.94, 0.72, 0.18, 1.0)
	elif equipped:
		card_style.bg_color = Color(0.94, 0.99, 0.95, 1.0)
		card_style.set_border_width_all(2)
		card_style.border_color = Color(0.24, 0.70, 0.42, 1.0)
	else:
		card_style.bg_color = Color(0.99, 0.98, 0.95, 1.0)
		card_style.set_border_width_all(2 if rarity != "Común" else 1)
		card_style.border_color = rarity_col.lightened(0.25) if rarity != "Común" else Color(0.82, 0.87, 0.92, 1.0)

	add_theme_stylebox_override("panel", card_style)

	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.90, 0.94, 0.98, 1.0)
	frame_style.set_corner_radius_all(10)
	thumb_frame.add_theme_stylebox_override("panel", frame_style)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			card_selected.emit(_item_data)
			accept_event()
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			card_selected.emit(_item_data)
			accept_event()
