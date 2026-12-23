class_name CatalogItemCard
extends PanelContainer
## Tarjeta visual fantástica y colorida para catálogos de personalización y tienda.

signal card_selected(item_data: Dictionary)

const RARITY_COLORS := {
	"Común": Color(0.24, 0.66, 0.90, 1.0),
	"Poco común": Color(0.18, 0.72, 0.44, 1.0),
	"Raro": Color(0.16, 0.52, 0.96, 1.0),
	"Épico": Color(0.60, 0.32, 0.88, 1.0),
	"Legendario": Color(0.96, 0.68, 0.12, 1.0),
}

const RARITY_BG := {
	"Común": Color(0.88, 0.96, 1.0, 1.0),
	"Poco común": Color(0.87, 0.98, 0.91, 1.0),
	"Raro": Color(0.86, 0.93, 1.0, 1.0),
	"Épico": Color(0.94, 0.88, 1.0, 1.0),
	"Legendario": Color(1.0, 0.95, 0.80, 1.0),
}

@onready var rarity_badge: PanelContainer = $VBox/TopRow/RarityBadge
@onready var rarity_label: Label = $VBox/TopRow/RarityBadge/RarityLabel
@onready var new_badge: PanelContainer = $VBox/TopRow/NewBadge
@onready var thumb_frame: PanelContainer = $VBox/ThumbFrame
@onready var thumb_rect: TextureRect = $VBox/ThumbFrame/ThumbRect
@onready var name_label: Label = $VBox/NameLabel
@onready var status_badge: PanelContainer = $VBox/StatusBadge
@onready var status_label: Label = $VBox/StatusBadge/StatusLabel

var _item_data: Dictionary = {}
var _is_selected: bool = false
var _rarity_name: String = "Común"
var _shimmer_time: float = 0.0
var _card_style: StyleBoxFlat = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	gui_input.connect(_on_gui_input)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	if not _item_data.is_empty():
		_refresh_ui()


func setup(data: Dictionary, selected: bool) -> void:
	_item_data = data
	_is_selected = selected
	if is_node_ready():
		_refresh_ui()


func _process(delta: float) -> void:
	if _card_style == null:
		return
	if _rarity_name == "Legendario" or _rarity_name == "Épico":
		_shimmer_time += delta * 2.8
		var pulse := 0.5 + 0.5 * sin(_shimmer_time)
		var base_col: Color = RARITY_COLORS.get(_rarity_name, RARITY_COLORS["Común"])
		_card_style.border_color = base_col.lerp(Color(1.0, 0.94, 0.55, 1.0), pulse * 0.45)


func _refresh_ui() -> void:
	var data := _item_data
	var selected := _is_selected

	var item_name: String = str(data.get("name", "Artículo"))
	var rarity: String = str(data.get("rarity", "Común"))
	_rarity_name = rarity
	var unlocked: bool = bool(data.get("unlocked", true))
	var equipped: bool = bool(data.get("equipped", false))
	var price: int = int(data.get("price", 0))
	var thumb_path: String = str(data.get("thumb", ""))
	var compat_note: String = str(data.get("compat_note", ""))
	var is_new: bool = bool(data.get("is_new", false))

	name_label.text = item_name
	rarity_label.text = ("★ " + rarity.to_upper()) if rarity == "Legendario" else rarity.to_upper()

	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = RARITY_COLORS.get(rarity, RARITY_COLORS["Común"])
	badge_style.set_corner_radius_all(10)
	badge_style.content_margin_left = 8
	badge_style.content_margin_right = 8
	badge_style.content_margin_top = 2
	badge_style.content_margin_bottom = 2
	rarity_badge.add_theme_stylebox_override("panel", badge_style)

	new_badge.visible = is_new
	if is_new:
		var new_style := StyleBoxFlat.new()
		new_style.bg_color = Color(0.98, 0.42, 0.36, 1.0)
		new_style.set_corner_radius_all(10)
		new_style.content_margin_left = 6
		new_style.content_margin_right = 6
		new_style.content_margin_top = 2
		new_style.content_margin_bottom = 2
		new_badge.add_theme_stylebox_override("panel", new_style)

	if thumb_path != "" and ResourceLoader.exists(thumb_path):
		thumb_rect.texture = load(thumb_path) as Texture2D
		thumb_rect.modulate = Color(1, 1, 1, 1) if (unlocked and compat_note == "") else Color(0.76, 0.80, 0.86, 0.90)
	else:
		thumb_rect.texture = null

	var status_col := Color(0.14, 0.64, 0.88, 1.0)
	if compat_note != "":
		status_label.text = compat_note
		status_col = Color(0.55, 0.60, 0.68, 1.0)
	elif equipped:
		status_label.text = "✓ EQUIPADO"
		status_col = Color(0.16, 0.68, 0.38, 1.0)
	elif unlocked:
		status_label.text = "DISPONIBLE"
		status_col = Color(0.14, 0.62, 0.88, 1.0)
	else:
		status_label.text = "🪙 %d" % price
		status_col = Color(0.94, 0.56, 0.14, 1.0)

	var st_style := StyleBoxFlat.new()
	st_style.bg_color = status_col
	st_style.set_corner_radius_all(10)
	st_style.content_margin_left = 8
	st_style.content_margin_right = 8
	st_style.content_margin_top = 3
	st_style.content_margin_bottom = 3
	status_badge.add_theme_stylebox_override("panel", st_style)

	_apply_card_style(selected, equipped, rarity)
	if selected:
		pivot_offset = size * 0.5
		scale = Vector2(0.94, 0.94)
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _apply_card_style(selected: bool, equipped: bool, rarity: String = "Común") -> void:
	var rarity_col: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["Común"])
	var card_style := StyleBoxFlat.new()
	card_style.set_corner_radius_all(16)
	card_style.shadow_color = Color(0.08, 0.24, 0.40, 0.16)
	card_style.shadow_size = 7
	card_style.shadow_offset = Vector2(0, 4)
	card_style.content_margin_left = 8
	card_style.content_margin_right = 8
	card_style.content_margin_top = 8
	card_style.content_margin_bottom = 8

	if selected:
		card_style.bg_color = Color(1.0, 0.98, 0.88, 1.0)
		card_style.set_border_width_all(3)
		card_style.border_color = Color(0.98, 0.72, 0.14, 1.0)
	elif equipped:
		card_style.bg_color = Color(0.92, 1.0, 0.94, 1.0)
		card_style.set_border_width_all(3)
		card_style.border_color = Color(0.18, 0.74, 0.42, 1.0)
	else:
		card_style.bg_color = Color(1.0, 0.99, 0.96, 1.0)
		card_style.set_border_width_all(2)
		card_style.border_color = rarity_col.lightened(0.22)

	_card_style = card_style
	add_theme_stylebox_override("panel", card_style)

	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = RARITY_BG.get(rarity, RARITY_BG["Común"])
	frame_style.set_corner_radius_all(12)
	frame_style.set_border_width_all(1)
	frame_style.border_color = rarity_col.lightened(0.5)
	thumb_frame.add_theme_stylebox_override("panel", frame_style)


func _on_mouse_entered() -> void:
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_SINE)


func _on_mouse_exited() -> void:
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_SINE)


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
