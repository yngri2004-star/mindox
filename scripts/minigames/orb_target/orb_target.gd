extends Node3D
## Tiro al Blanco Mágico / Orbes (Orb Target):
## Activa los orbes brillantes en secuencia por las islas para sumar combos de equipo.

const RETURN_SCENE := "res://scenes/environments/nexus_arena.tscn"

@onready var hud: CanvasLayer = $GameHud
@onready var orbs_root: Node3D = $OrbsRoot

var _next_idx: int = 0
var _orbs: Array[Area3D] = []
var _time_accum: float = 0.0
var _time_left: float = 60.0
var _combo: int = 0
var _last_shown_sec: int = -1


func _play_sfx(sfx_name: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)


func _ready() -> void:
	CelestialArenaBackdrop.attach_to(self)
	if not NakamaManager.expedition_event_received.is_connected(_on_net_event):
		NakamaManager.expedition_event_received.connect(_on_net_event)
	_spawn_orbs()
	_highlight_next()


func _on_net_event(data: Dictionary) -> void:
	if str(data.get("event", "")) != "orb_hit":
		return
	var idx: int = int(str(data.get("id", "-1")))
	if idx == _next_idx and idx >= 0 and idx < _orbs.size():
		_advance_orb(idx, false)


func _advance_orb(idx: int, is_local: bool) -> void:
	_combo += 1
	var cycle_bonus: bool = idx == _orbs.size() - 1
	if is_local:
		var pts: int = 60 if cycle_bonus else 35
		var coins: int = 20 if cycle_bonus else 10
		MissionManager.session_score += pts
		GameState.total_score += pts
		GameState.add_rewards(10, coins)
		hud.set_score(MissionManager.session_score)
	_play_sfx("victory" if cycle_bonus else "collect")
	_pulse_orb(_orbs[idx])
	_next_idx = (idx + 1) % _orbs.size()
	_highlight_next()


func _spawn_orbs() -> void:
	var spots := [
		Vector3(-4.5, 1.4, 2.0), Vector3(4.5, 1.4, 2.0),
		Vector3(-5.0, 2.0, -4.0), Vector3(5.0, 2.0, -4.0),
		Vector3(0.0, 2.6, -7.5),
	]
	for i in spots.size():
		var area := Area3D.new()
		area.position = spots[i]
		area.set_meta("base_pos", spots[i])
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.65
		sm.height = 1.3
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.4, 0.45, 0.55, 1.0)
		sm.material = mat
		mi.mesh = sm
		mi.name = "OrbMesh"
		area.add_child(mi)

		var lbl := Label3D.new()
		lbl.text = str(i + 1)
		lbl.position = Vector3(0, 1.15, 0)
		lbl.font_size = 48
		area.add_child(lbl)

		var col := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 1.1
		col.shape = sp
		area.add_child(col)

		var idx := i
		area.body_entered.connect(func(body: Node3D) -> void:
			if body is CharacterBody3D and idx == _next_idx:
				_advance_orb(idx, true)
				NakamaManager.send_expedition_event("orb_hit", str(idx))
		)
		orbs_root.add_child(area)
		_orbs.append(area)


func _pulse_orb(orb: Area3D) -> void:
	var tw := create_tween()
	tw.tween_property(orb, "scale", Vector3.ONE * 1.4, 0.12)
	tw.tween_property(orb, "scale", Vector3.ONE, 0.16)


func _highlight_next() -> void:
	for i in _orbs.size():
		var mi := _orbs[i].get_node("OrbMesh") as MeshInstance3D
		var mat := (mi.mesh as SphereMesh).material as StandardMaterial3D
		if i == _next_idx:
			mat.albedo_color = Color(1.0, 0.78, 0.16, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.72, 0.14, 1.0)
			mat.emission_energy_multiplier = 1.8
		else:
			mat.albedo_color = Color(0.32, 0.42, 0.58, 1.0)
			mat.emission_enabled = false
	hud.set_objective("Orbes Mágicos · Toca #%d · Combo: %d (%ds)" % [
		_next_idx + 1,
		_combo,
		ceili(maxf(_time_left, 0.0)),
	])


func _process(delta: float) -> void:
	_time_accum += delta
	for i in _orbs.size():
		var base: Vector3 = _orbs[i].get_meta("base_pos")
		_orbs[i].position.y = base.y + sin(_time_accum * 2.2 + float(i)) * 0.45
	_time_left -= delta
	var shown_sec: int = maxi(int(ceil(_time_left)), 0)
	if shown_sec != _last_shown_sec:
		_last_shown_sec = shown_sec
		hud.set_objective("Orbes Mágicos · Toca #%d · Combo: %d (%ds)" % [_next_idx + 1, _combo, shown_sec])
	if _time_left <= 0.0:
		set_process(false)
		hud.timer_running = false
		var won: bool = _combo >= 5
		GameState.matches_played += 1
		if won:
			GameState.wins += 1
		GameState.record_match("ORBES MÁGICOS", won, MissionManager.session_score)
		_play_sfx("victory" if won else "alert")
		hud.set_objective("¡Tiempo! Combo final: %d · Volviendo al Hub..." % _combo)
		await get_tree().create_timer(1.5).timeout
		if is_inside_tree():
			get_tree().paused = false
			get_tree().change_scene_to_file(RETURN_SCENE)


func _on_fall_net_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.global_position = Vector3(0, 1.0, 6.0)
		body.velocity = Vector3.ZERO


func _on_return_portal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", RETURN_SCENE)
