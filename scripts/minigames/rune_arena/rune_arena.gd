extends Node3D
## Losas de Runas 3D (Rune Memory Arena):
## El cristal gigante muestra un color; corre y párate sobre la losa correcta antes de que caigan las demás.

const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"
const RUNE_COLORS := [
	{"name": "RUBÍ", "color": Color(0.92, 0.24, 0.28, 1.0)},
	{"name": "ESMERALDA", "color": Color(0.18, 0.82, 0.44, 1.0)},
	{"name": "ZAFIRO", "color": Color(0.18, 0.58, 0.96, 1.0)},
	{"name": "ORO", "color": Color(0.96, 0.74, 0.16, 1.0)},
]

@onready var hud: CanvasLayer = $GameHud
@onready var slabs_root: Node3D = $SlabsRoot
@onready var sky_crystal_mesh: MeshInstance3D = $SkyCrystal

var _target_idx: int = 0
var _round_num: int = 1
var _phase_timer: float = 4.5
var _showing_result: bool = false
var _sky_mat: StandardMaterial3D = null
var _falling_out: bool = false


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _ready() -> void:
	CelestialArenaBackdrop.attach_to(self)
	_sky_mat = StandardMaterial3D.new()
	_sky_mat.emission_enabled = true
	_sky_mat.emission_energy_multiplier = 1.6
	sky_crystal_mesh.material_override = _sky_mat
	_build_slabs()
	_start_round()


func _build_slabs() -> void:
	var offsets := [Vector3(-3.2, 0, -3.2), Vector3(3.2, 0, -3.2), Vector3(-3.2, 0, 3.2), Vector3(3.2, 0, 3.2)]
	for i in 4:
		var slab := StaticBody3D.new()
		slab.position = offsets[i]
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(5.2, 0.5, 5.2)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = RUNE_COLORS[i]["color"]
		mat.emission_enabled = true
		mat.emission = RUNE_COLORS[i]["color"]
		mat.emission_energy_multiplier = 0.25
		bm.material = mat
		mi.mesh = bm
		slab.add_child(mi)
		var col := CollisionShape3D.new()
		var cs := BoxShape3D.new()
		cs.size = Vector3(5.2, 0.5, 5.2)
		col.shape = cs
		slab.add_child(col)
		slabs_root.add_child(slab)


func _start_round() -> void:
	_showing_result = false
	_phase_timer = maxf(2.6, 4.6 - float(_round_num) * 0.25)
	_target_idx = randi() % 4
	for i in slabs_root.get_child_count():
		var s := slabs_root.get_child(i) as Node3D
		s.visible = true
		s.position.y = 0.0
	var col_target: Color = RUNE_COLORS[_target_idx]["color"]
	_sky_mat.albedo_color = col_target
	_sky_mat.emission = col_target
	hud.set_objective("Ronda %d · ¡Corre a la losa %s!" % [_round_num, RUNE_COLORS[_target_idx]["name"]])


func _process(delta: float) -> void:
	if is_instance_valid(sky_crystal_mesh):
		sky_crystal_mesh.rotate_y(delta * 1.6)
	_phase_timer -= delta
	if _phase_timer <= 0.0:
		if not _showing_result:
			_showing_result = true
			_phase_timer = 2.0
			for i in slabs_root.get_child_count():
				if i != _target_idx:
					var s := slabs_root.get_child(i) as Node3D
					var tw := create_tween()
					tw.tween_property(s, "position:y", -14.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					tw.tween_callback(func() -> void:
						if is_instance_valid(s):
							s.visible = false
					)
			MissionManager.session_score += 40
			GameState.add_rewards(12, 12)
			_play_sfx("collect")
			hud.set_score(MissionManager.session_score)
			hud.set_objective("¡Bien! +12 monedas · Siguiente ronda...")
		else:
			_round_num += 1
			_start_round()
	elif not _showing_result:
		hud.set_objective("Ronda %d · Losa %s (%ds)" % [_round_num, RUNE_COLORS[_target_idx]["name"], ceili(_phase_timer)])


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
	if body is CharacterBody3D and not _falling_out:
		_falling_out = true
		_play_sfx("alert")
		if body.has_method("play_void_fall_anim"):
			body.play_void_fall_anim()
		hud.set_objective("¡Caíste en Ronda %d! Volviendo a intentar..." % _round_num)
		_show_fall_banner("¡CAÍSTE!\nVolviendo a jugar...")
		await get_tree().create_timer(1.35).timeout
		get_tree().reload_current_scene()


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
