extends Node3D
## Baldosas Celestiales (Sky Tiles Survival):
## Las plataformas brillan al pisarlas y caen tras unos instantes. ¡Sobrevive todas las rondas!

const GRID_SIZE := 5
const TILE_SPACING := 2.7
const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"

@onready var hud: CanvasLayer = $GameHud
@onready var player: CharacterBody3D = $Player
@onready var tiles_root: Node3D = $TilesRoot

var _round_num: int = 1
var _round_timer: float = 12.0
var _rounds_cleared: int = 0
var _alive: bool = true
var _last_shown_sec: int = -1


func _ready() -> void:
	CelestialArenaBackdrop.attach_to(self)
	hud.set_objective("Baldosas Celestiales · Ronda 1 (12s)")
	_build_grid()


func _build_grid() -> void:
	for ch in tiles_root.get_children():
		ch.queue_free()
	var half := (GRID_SIZE - 1) * 0.5
	for ix in GRID_SIZE:
		for iz in GRID_SIZE:
			var tile := StaticBody3D.new()
			tile.position = Vector3((ix - half) * TILE_SPACING, 0.0, (iz - half) * TILE_SPACING)
			var mesh_inst := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(2.3, 0.35, 2.3)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.24, 0.72, 0.92, 1.0) if (ix + iz) % 2 == 0 else Color(0.32, 0.82, 0.66, 1.0)
			mat.roughness = 0.35
			bm.material = mat
			mesh_inst.mesh = bm
			tile.add_child(mesh_inst)

			var col := CollisionShape3D.new()
			var cs := BoxShape3D.new()
			cs.size = Vector3(2.3, 0.35, 2.3)
			col.shape = cs
			tile.add_child(col)

			var area := Area3D.new()
			var acol := CollisionShape3D.new()
			var acs := BoxShape3D.new()
			acs.size = Vector3(2.0, 0.6, 2.0)
			acol.shape = acs
			area.position = Vector3(0, 0.35, 0)
			area.add_child(acol)
			area.body_entered.connect(_on_tile_stepped.bind(tile, mat))
			tile.add_child(area)
			tiles_root.add_child(tile)


func _on_tile_stepped(body: Node3D, tile: StaticBody3D, mat: StandardMaterial3D) -> void:
	if not (body is CharacterBody3D) or not is_instance_valid(tile) or tile.has_meta("falling"):
		return
	tile.set_meta("falling", true)
	mat.albedo_color = Color(0.98, 0.64, 0.20, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.98, 0.56, 0.14, 1.0)
	var tw := create_tween()
	tw.tween_interval(0.65)
	tw.tween_property(tile, "position:y", -8.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(tile.queue_free)


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _process(delta: float) -> void:
	if not _alive:
		return
	_round_timer -= delta
	var shown_sec: int = maxi(int(ceil(_round_timer)), 0)
	if shown_sec != _last_shown_sec:
		_last_shown_sec = shown_sec
		hud.set_objective("Ronda %d · Siguiente en %ds" % [_round_num, shown_sec])
	if _round_timer <= 0.0:
		_rounds_cleared += 1
		_round_num += 1
		_round_timer = maxf(7.0, 12.5 - float(_round_num) * 0.5)
		_last_shown_sec = -1
		MissionManager.session_score += 50
		GameState.total_score += 50
		GameState.add_rewards(15, 15)
		_play_sfx("collect")
		hud.set_score(MissionManager.session_score)
		hud.set_objective("¡Ronda %d! (+15 monedas)" % _round_num)
		_build_grid()


func _show_fall_banner(text: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.10, 0.22, 0.0)
	layer.add_child(bg)
	var lbl := Label.new()
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 42)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.08, 0.16, 1.0))
	lbl.add_theme_constant_override("outline_size", 10)
	layer.add_child(lbl)
	add_child(layer)
	var tw := create_tween()
	tw.tween_property(bg, "color:a", 0.58, 0.55)


func _on_fall_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and _alive:
		_alive = false
		hud.timer_running = false
		var won: bool = _rounds_cleared >= 3
		_play_sfx("victory" if won else "alert")
		if body.has_method("play_void_fall_anim"):
			body.play_void_fall_anim()
		GameState.matches_played += 1
		if won:
			GameState.wins += 1
		GameState.record_match("BALDOSAS CELESTIALES", won, _rounds_cleared * 50)
		hud.set_objective("¡Fin en Ronda %d! Rondas superadas: %d" % [_round_num, _rounds_cleared])
		_show_fall_banner("¡CAÍSTE!\nRondas: %d · Reiniciando..." % _rounds_cleared)
		await get_tree().create_timer(1.5).timeout
		if is_inside_tree():
			get_tree().paused = false
			get_tree().reload_current_scene()


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
