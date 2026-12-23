class_name CatalogItemCard
extends PanelContainer
## Ranura híbrida (NinePatchRect 3D Blender + contraste Arcano Nocturno).

signal card_selected(item_data: Dictionary)

const TEX_SLOT_STONE := preload("res://assets/ui/celestial/slot_stone_frame.png")
const TEX_SLOT_LEGENDARY := preload("res://assets/ui/celestial/slot_legendary_frame.png")

const RARITY_COLORS := {
	"Común": Color("#33A3E0"),
	"Poco común": Color("#29B870"),
	"Raro": Color("#2480F5"),
	"Épico": Color("#944DE0"),
	"Legendario": Color("#F5A81F"),
}

const RARITY_BG := {
	"Común": Color("#EDE4DA"),
	"Poco común": Color("#E2F2E8"),
	"Raro": Color("#E2ECF8"),
	"Épico": Color("#EFE4F8"),
	"Legendario": Color("#FBF0D4"),
}

@onready var slot_frame: NinePatchRect = $SlotFrame
@onready var rarity_badge: PanelContainer = $ContentMargin/VBox/TopRow/RarityBadge
@onready var rarity_label: Label = $ContentMargin/VBox/TopRow/RarityBadge/RarityLabel
@onready var new_badge: PanelContainer = $ContentMargin/VBox/TopRow/NewBadge
@onready var thumb_frame: PanelContainer = $ContentMargin/VBox/ThumbFrame
@onready var thumb_rect: TextureRect = $ContentMargin/VBox/ThumbFrame/ThumbMargin/ThumbRect
@onready var placeholder_label: Label = $ContentMargin/VBox/ThumbFrame/ThumbMargin/PlaceholderLabel
@onready var name_label: Label = $ContentMargin/VBox/NameLabel
@onready var status_badge: PanelContainer = $ContentMargin/VBox/StatusBadge
@onready var status_label: Label = $ContentMargin/VBox/StatusBadge/StatusLabel

var _item_data: Dictionary = {}
var _is_selected: bool = false
var _rarity_name: String = "Común"
var _shimmer_time: float = 0.0
var _base_frame_modulate: Color = Color(1, 1, 1, 1)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	gui_input.connect(_on_gui_input)
	mouse_entered.connect(_on_hover_in)
	mouse_exited.connect(_on_hover_out)
	focus_entered.connect(_on_hover_in)
	focus_exited.connect(_on_hover_out)
	if not _item_data.is_empty():
		_refresh_ui()


func setup(data: Dictionary, selected: bool) -> void:
	_item_data = data
	_is_selected = selected
	if is_node_ready():
		_refresh_ui()


func _process(delta: float) -> void:
	if slot_frame == null:
		return
	if _rarity_name == "Legendario" or _rarity_name == "Épico":
		_shimmer_time += delta * 2.5
		var pulse := 0.5 + 0.5 * sin(_shimmer_time)
		var glow := Color(1.08, 0.96, 0.72, 1.0) if _rarity_name == "Legendario" else Color(0.98, 0.88, 1.08, 1.0)
		slot_frame.self_modulate = _base_frame_modulate.lerp(glow, pulse * 0.30)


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
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status_label.clip_text = true
	status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	thumb_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rarity_label.text = ("✦ " + rarity.to_upper()) if rarity == "Legendario" else rarity.to_upper()

	var rarity_col: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["Común"])
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = rarity_col.darkened(0.25)
	badge_style.set_corner_radius_all(6)
	badge_style.set_border_width_all(1)
	badge_style.border_color = rarity_col.lightened(0.2)
	badge_style.content_margin_left = 9
	badge_style.content_margin_right = 9
	badge_style.content_margin_top = 2
	badge_style.content_margin_bottom = 3
	rarity_badge.add_theme_stylebox_override("panel", badge_style)

	new_badge.visible = is_new
	if is_new:
		var new_style := StyleBoxFlat.new()
		new_style.bg_color = Color("#F56157")
		new_style.set_corner_radius_all(6)
		new_style.content_margin_left = 6
		new_style.content_margin_right = 6
		new_style.content_margin_top = 2
		new_style.content_margin_bottom = 2
		new_badge.add_theme_stylebox_override("panel", new_style)

	if thumb_path != "" and ResourceLoader.exists(thumb_path):
		var tex := load(thumb_path) as Texture2D
		if tex and bool(data.get("portrait_crop", false)):
			var sz := tex.get_size()
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2(sz.x * 0.16, sz.y * 0.04, sz.x * 0.68, sz.y * 0.64)
			thumb_rect.texture = atlas
		else:
			thumb_rect.texture = tex
		thumb_rect.modulate = Color(1, 1, 1, 1) if (unlocked and compat_note == "") else Color(0.75, 0.78, 0.85, 0.88)
		if is_instance_valid(placeholder_label):
			placeholder_label.visible = false
	else:
		thumb_rect.texture = null
		if is_instance_valid(placeholder_label):
			placeholder_label.visible = true

	var status_col := Color(0.14, 0.28, 0.48, 1.0)
	if compat_note != "":
		status_label.text = compat_note
		status_col = Color(0.32, 0.28, 0.24, 1.0)
	elif equipped:
		status_label.text = "✦ EQUIPADO"
		status_col = Color(0.08, 0.42, 0.22, 1.0)
	elif unlocked:
		status_label.text = "DISPONIBLE"
		status_col = Color(0.12, 0.30, 0.52, 1.0)
	else:
		status_label.text = "🪙 %d" % price
		status_col = Color(0.52, 0.28, 0.04, 1.0)

	status_label.add_theme_color_override("font_color", status_col)
	var st_style := StyleBoxFlat.new()
	st_style.bg_color = Color(0.97, 0.90, 0.82, 0.96)
	st_style.set_corner_radius_all(6)
	st_style.set_border_width_all(1)
	st_style.border_color = status_col.lightened(0.25)
	st_style.content_margin_left = 7
	st_style.content_margin_right = 7
	st_style.content_margin_top = 2
	st_style.content_margin_bottom = 2
	status_badge.add_theme_stylebox_override("panel", st_style)

	_apply_card_style(selected, equipped, rarity)
	if selected:
		pivot_offset = size * 0.5
		scale = Vector2(0.96, 0.96)
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _apply_card_style(selected: bool, equipped: bool, rarity: String = "Común") -> void:
	slot_frame.texture = TEX_SLOT_LEGENDARY if rarity == "Legendario" else TEX_SLOT_STONE
	if selected:
		_base_frame_modulate = Color(1.06, 0.96, 0.72, 1.0)
	elif equipped:
		_base_frame_modulate = Color(0.86, 1.02, 0.88, 1.0)
	else:
		_base_frame_modulate = Color(1.0, 1.0, 1.0, 1.0)
	slot_frame.self_modulate = _base_frame_modulate

	var rarity_col: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["Común"])
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = RARITY_BG.get(rarity, RARITY_BG["Común"])
	frame_style.set_corner_radius_all(6)
	frame_style.set_border_width_all(2 if selected else 1)
	frame_style.border_color = Color(0.98, 0.78, 0.28, 1.0) if selected else rarity_col.darkened(0.10)
	thumb_frame.add_theme_stylebox_override("panel", frame_style)


func _on_hover_in() -> void:
	pivot_offset = size * 0.5
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "modulate", Color(1.08, 1.06, 1.02, 1.0), 0.12)


func _on_hover_out() -> void:
	pivot_offset = size * 0.5
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.12)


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
