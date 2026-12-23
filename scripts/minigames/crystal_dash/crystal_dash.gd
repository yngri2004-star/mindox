extends Node3D
## Caza de Cristales (Crystal Dash):
## Recolecta cristales mágicos por islas y plataformas móviles antes de que acabe el tiempo.

const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"

@onready var hud: CanvasLayer = $GameHud
@onready var crystals_root: Node3D = $CrystalsRoot
@onready var moving_plat: AnimatableBody3D = $MovingPlatform
@onready var player: CharacterBody3D = $Player

var _time_left: float = 60.0
var _collected: int = 0
var _time_accum: float = 0.0
var _last_shown_sec: int = -1


func _ready() -> void:
	CelestialArenaBackdrop.attach_to(self)
	if not NakamaManager.expedition_event_received.is_connected(_on_net_event):
		NakamaManager.expedition_event_received.connect(_on_net_event)
	hud.set_objective("Caza de Cristales · Recoge cristales (60s)")
	_spawn_crystals()


func _spawn_crystals() -> void:
	var positions := [
		Vector3(-4.5, 1.2, 3.0), Vector3(4.5, 1.2, 3.0), Vector3(0, 1.2, -3.5),
		Vector3(-6.0, 2.2, -6.0), Vector3(6.0, 2.2, -6.0), Vector3(0, 2.8, -10.5),
		Vector3(-3.0, 1.2, 7.5), Vector3(3.0, 1.2, 7.5),
	]
	for i in positions.size():
		_create_crystal(positions[i], i)


func _on_net_event(data: Dictionary) -> void:
	if str(data.get("event", "")) != "dash_crys":
		return
	var idx: int = int(str(data.get("id", "-1")))
	if idx >= 0 and idx < crystals_root.get_child_count():
		var area := crystals_root.get_child(idx) as Area3D
		if area and area.visible:
			_hide_and_respawn_crystal(area)


func _hide_and_respawn_crystal(area: Area3D) -> void:
	area.visible = false
	area.set_deferred("monitoring", false)
	await get_tree().create_timer(5.0).timeout
	if is_instance_valid(area) and is_inside_tree():
		area.visible = true
		area.set_deferred("monitoring", true)


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _create_crystal(pos: Vector3, idx: int) -> void:
	var area := Area3D.new()
	area.name = "Crystal_%d" % idx
	area.position = pos
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.35
	cm.height = 0.95
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.92, 0.98, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.14, 0.86, 0.98, 1.0)
	mat.emission_energy_multiplier = 1.4
	cm.material = mat
	mi.mesh = cm
	area.add_child(mi)
	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.85
	col.shape = sp
	area.add_child(col)
	area.body_entered.connect(func(body: Node3D) -> void:
		if body is CharacterBody3D and area.visible:
			_collected += 1
			var bonus: int = 10 if GameState.profession_id.to_upper() == "RECOLECTOR" else 0
			MissionManager.session_score += 25 + bonus
			GameState.total_score += 25 + bonus
			GameState.add_rewards(8, 8 + (bonus / 2))
			_play_sfx("collect")
			hud.set_score(MissionManager.session_score)
			hud.set_objective("Cristales: %d · Tiempo: %ds" % [_collected, ceili(_time_left)])
			NakamaManager.send_expedition_event("dash_crys", str(idx))
			await _hide_and_respawn_crystal(area)
	)
	crystals_root.add_child(area)


func _process(delta: float) -> void:
	_time_accum += delta
	if is_instance_valid(moving_plat):
		moving_plat.position.x = sin(_time_accum * 1.4) * 3.8
	for c in crystals_root.get_children():
		if c is Node3D and c.visible:
			c.rotate_y(delta * 2.2)

	_time_left -= delta
	var shown_sec: int = maxi(int(ceil(_time_left)), 0)
	if shown_sec != _last_shown_sec:
		_last_shown_sec = shown_sec
		hud.set_objective("Cristales: %d · Tiempo: %ds" % [_collected, shown_sec])
	if _time_left <= 0.0:
		set_process(false)
		hud.timer_running = false
		var won: bool = _collected >= 5
		var end_coins: int = 30 if won else 10
		GameState.add_rewards(25 if won else 10, end_coins)
		GameState.matches_played += 1
		if won:
			GameState.wins += 1
		GameState.record_match("CAZA DE CRISTALES", won, _collected * 25)
		_play_sfx("victory" if won else "alert")
		hud.set_objective("¡Tiempo! Cristales: %d (+%d monedas) · Volviendo al Hub..." % [_collected, end_coins])
		await get_tree().create_timer(1.8).timeout
		if is_inside_tree():
			get_tree().paused = false
			get_tree().change_scene_to_file(RETURN_SCENE)


func _on_fall_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.global_position = Vector3(0, 1.2, 8.0)
		body.velocity = Vector3.ZERO


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
