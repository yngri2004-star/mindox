extends Node3D
## Constructor de Puentes (Rescue & Build Cooperativo):
## Recoge 4 paquetes de madera/piedra para construir el puente y rescata al zorro atrapado.

const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"

@onready var hud: CanvasLayer = $GameHud
@onready var materials_root: Node3D = $MaterialsRoot
@onready var bridge_body: StaticBody3D = $BridgeBody
@onready var rescue_area: Area3D = $RescueArea
@onready var fox_npc: Node3D = $FoxCompanion

var _materials_collected: int = 0
var _needed: int = 4
var _bridge_built: bool = false
var _rescued: bool = false
var _is_constructor: bool = false
var _is_collector: bool = false


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _ready() -> void:
	CelestialArenaBackdrop.attach_to(self)
	if not NakamaManager.expedition_event_received.is_connected(_on_net_event):
		NakamaManager.expedition_event_received.connect(_on_net_event)
	_is_constructor = GameState.profession_id.to_upper() in ["BUILDER", "CONSTRUCTOR"]
	_is_collector = GameState.profession_id.to_upper() in ["GATHERER", "RECOLECTOR"]
	_needed = 3 if _is_constructor else 4
	bridge_body.visible = false
	bridge_body.process_mode = Node.PROCESS_MODE_DISABLED
	var bonus_hint: String = ""
	if _is_constructor:
		bonus_hint = " [Constructor: -1 material]"
	elif _is_collector:
		bonus_hint = " [Recolector: +puntos extra]"
	hud.set_objective("Recoge materiales (%d/%d)%s" % [_materials_collected, _needed, bonus_hint])
	_spawn_materials()


func _on_net_event(data: Dictionary) -> void:
	var ev: String = str(data.get("event", ""))
	if ev == "bridge_mat":
		var idx: int = int(str(data.get("id", "-1")))
		if idx >= 0 and idx < materials_root.get_child_count():
			var area := materials_root.get_child(idx) as Area3D
			if area and area.visible:
				area.visible = false
				area.set_deferred("monitoring", false)
				_materials_collected += 1
				_play_sfx("collect")
				if _materials_collected >= _needed:
					_build_bridge()
				else:
					hud.set_objective("Materiales: %d/%d para construir el puente" % [_materials_collected, _needed])
	elif ev == "bridge_built":
		_build_bridge()


func _spawn_materials() -> void:
	var spots := [Vector3(-4.5, 0.8, 3.0), Vector3(4.5, 0.8, 3.0), Vector3(-5.0, 0.8, -1.5), Vector3(5.0, 0.8, -1.5)]
	for i in spots.size():
		var pos: Vector3 = spots[i]
		var area := Area3D.new()
		area.position = pos
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.9, 0.5, 0.9)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.86, 0.58, 0.22, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.9, 0.6, 0.2, 1.0)
		mat.emission_energy_multiplier = 0.6
		bm.material = mat
		mi.mesh = bm
		area.add_child(mi)
		var col := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 0.95
		col.shape = sp
		area.add_child(col)
		var mat_idx := i
		area.body_entered.connect(func(body: Node3D) -> void:
			if body is CharacterBody3D and area.visible:
				area.visible = false
				area.set_deferred("monitoring", false)
				_materials_collected += 1
				var pts_gain: int = 35 if _is_collector else 25
				var coin_gain: int = 10 if _is_collector else 6
				MissionManager.session_score += pts_gain
				GameState.total_score += pts_gain
				GameState.add_rewards(6, coin_gain)
				_play_sfx("collect")
				hud.set_score(MissionManager.session_score)
				NakamaManager.send_expedition_event("bridge_mat", str(mat_idx))
				if _materials_collected >= _needed:
					_build_bridge()
					NakamaManager.send_expedition_event("bridge_built", "main")
				else:
					hud.set_objective("Materiales: %d/%d para construir el puente" % [_materials_collected, _needed])
		)
		materials_root.add_child(area)


func _build_bridge() -> void:
	if _bridge_built:
		return
	_bridge_built = true
	bridge_body.visible = true
	bridge_body.process_mode = Node.PROCESS_MODE_INHERIT
	hud.set_objective("¡Puente construido! Cruza y rescata al Zorro Aventurero")


func _process(delta: float) -> void:
	for m in materials_root.get_children():
		if m is Node3D and m.visible:
			m.rotate_y(delta * 1.8)
	if is_instance_valid(fox_npc):
		fox_npc.rotate_y(delta * 0.8)


func _on_rescue_area_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and _bridge_built and not _rescued:
		_rescued = true
		hud.timer_running = false
		AudioManager.play_sfx("victory")
		MissionManager.session_score += 120
		GameState.total_score += 120
		GameState.wins += 1
		GameState.matches_played += 1
		GameState.add_rewards(30, 35)
		GameState.record_match("CONSTRUCTOR DE PUENTES", true, MissionManager.session_score)
		hud.set_score(MissionManager.session_score)
		hud.set_objective("¡Rescate completado! (+35 monedas) Volviendo al Hub...")
		await get_tree().create_timer(2.0).timeout
		if is_inside_tree():
			get_tree().paused = false
			get_tree().change_scene_to_file(RETURN_SCENE)


func _on_fall_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.global_position = Vector3(0, 1.0, 5.0)
		body.velocity = Vector3.ZERO


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
