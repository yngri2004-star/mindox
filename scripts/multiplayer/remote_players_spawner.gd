extends Node3D
## Sincroniza posición, rotación, animación y apariencia de jugadores remotos con Nakama.
## Optimizado con caché de nodos, hash estable y envío por delta para Android/Render Free.

const REMOTE_PLAYER_SCENE := preload("res://scenes/player/remote_player.tscn")
const SEND_INTERVAL := 0.08 # ~12.5 Hz (suave con lerp).
const POS_EPSILON := 0.02
const ROT_EPSILON := 0.02
const SNAP_DISTANCE := 12.0

const SPECIES_SCENES := {
	"human_male": "res://assets/characters/humans/human_male.glb",
	"human_female": "res://assets/characters/humans/human_female.glb",
	"fox_male": "res://assets/characters/animals/fox_adventurer.glb",
	"fox_female": "res://assets/characters/animals/fox_adventurer.glb",
	"wolf_male": "res://assets/characters/animals/wolf_explorer.glb",
	"wolf_female": "res://assets/characters/animals/wolf_explorer.glb",
	"cat_male": "res://assets/characters/animals/cat_traveler.glb",
	"cat_female": "res://assets/characters/animals/cat_traveler.glb",
	"rabbit_male": "res://assets/characters/animals/rabbit_adventurer.glb",
	"rabbit_female": "res://assets/characters/animals/rabbit_adventurer.glb",
}

@export var local_player_path: NodePath = NodePath("../Player")

var _local_player: CharacterBody3D = null
var _local_visuals: Node3D = null
var _remote_nodes: Dictionary = {} # user_id -> Node3D
var _remote_visuals: Dictionary = {} # user_id -> Node3D
var _remote_anim_players: Dictionary = {} # user_id -> AnimationPlayer
var _remote_last_anim: Dictionary = {} # user_id -> String
var _target_positions: Dictionary = {} # user_id -> Vector3
var _target_rotations: Dictionary = {} # user_id -> float
var _applied_appearance_hash: Dictionary = {} # user_id -> int
var _scene_cache: Dictionary = {} # species_key -> PackedScene
var _send_timer: float = 0.0
var _last_sent_pos: Vector3 = Vector3(99999, 99999, 99999)
var _last_sent_rot: float = 99999.0
var _last_sent_anim: String = ""


func _ready() -> void:
	_local_player = get_node_or_null(local_player_path) as CharacterBody3D
	if _local_player:
		_local_visuals = _local_player.get_node_or_null("Visuals") as Node3D
	if NakamaManager.current_match_id.is_empty():
		set_process(false)
		return

	NakamaManager.players_updated.connect(_sync_player_list)
	NakamaManager.player_state_received.connect(_on_player_state_received)
	_sync_player_list(NakamaManager.players_in_match)


func _process(delta: float) -> void:
	if NakamaManager.current_match_id.is_empty() or _local_player == null:
		return

	_send_timer += delta
	if _send_timer >= SEND_INTERVAL:
		_send_timer = 0.0
		var pos: Vector3 = _local_player.global_position
		var rot_y: float = _local_visuals.rotation.y if is_instance_valid(_local_visuals) else 0.0
		var anim_name: String = str(_local_player.get("current_state")) if _local_player.get("current_state") != null else "idle"
		var moved: bool = pos.distance_to(_last_sent_pos) > POS_EPSILON or absf(angle_difference(rot_y, _last_sent_rot)) > ROT_EPSILON
		var anim_changed: bool = anim_name != _last_sent_anim
		if moved or anim_changed:
			_last_sent_pos = pos
			_last_sent_rot = rot_y
			_last_sent_anim = anim_name
			NakamaManager.send_player_transform(pos, rot_y, anim_name)

	var step: float = minf(14.0 * delta, 1.0)
	for user_id in _remote_nodes:
		var node: Node3D = _remote_nodes[user_id]
		if not is_instance_valid(node):
			continue
		if _target_positions.has(user_id):
			var target: Vector3 = _target_positions[user_id]
			var dist: float = node.global_position.distance_to(target)
			if dist > SNAP_DISTANCE:
				node.global_position = target
			elif dist > 0.005:
				node.global_position = node.global_position.lerp(target, step)
		if _target_rotations.has(user_id):
			var visuals: Node3D = _remote_visuals.get(user_id)
			if is_instance_valid(visuals):
				visuals.rotation.y = lerp_angle(visuals.rotation.y, _target_rotations[user_id], step)


func _canonical_hash(raw: Dictionary) -> int:
	var keys := raw.keys()
	keys.sort()
	var parts := PackedStringArray()
	for k in keys:
		parts.append("%s=%s" % [str(k), str(raw[k])])
	return "|".join(parts).hash()


func _configure_remote_anim(remote: Node3D, user_id: String) -> void:
	var ap := remote.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null:
		return
	for anim_name in ["idle", "walk", "run", "fall", "celebrate"]:
		if ap.has_animation(anim_name):
			ap.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
	if ap.has_animation("jump"):
		ap.get_animation("jump").loop_mode = Animation.LOOP_NONE
	_remote_anim_players[user_id] = ap
	var desired: String = str(_remote_last_anim.get(user_id, "idle"))
	if ap.has_animation(desired):
		ap.play(desired, 0.0)


func _play_remote_anim(user_id: String, anim_name: String) -> void:
	if anim_name.is_empty():
		return
	var prev: String = str(_remote_last_anim.get(user_id, ""))
	_remote_last_anim[user_id] = anim_name
	if prev == anim_name:
		return
	var ap: AnimationPlayer = _remote_anim_players.get(user_id)
	if is_instance_valid(ap) and ap.has_animation(anim_name) and ap.current_animation != anim_name:
		ap.play(anim_name, 0.12)


func _ensure_remote_node(user_id: String, info: Dictionary) -> Node3D:
	var remote: Node3D = _remote_nodes.get(user_id)
	if is_instance_valid(remote):
		return remote
	remote = REMOTE_PLAYER_SCENE.instantiate()
	add_child(remote)
	# Posición inicial segura junto al jugador local hasta recibir el primer paquete de red.
	if is_instance_valid(_local_player):
		remote.global_position = _local_player.global_position + Vector3(1.5, 0.1, 0.0)
	_remote_nodes[user_id] = remote
	var visuals := remote.get_node_or_null("Visuals") as Node3D
	if visuals:
		_remote_visuals[user_id] = visuals
	var label := remote.get_node_or_null("NameLabel") as Label3D
	if label:
		label.text = str(info.get("username", "Agente"))
	_configure_remote_anim(remote, user_id)
	return remote


func _sync_player_list(players: Dictionary) -> void:
	var my_id: String = NakamaManager.session.user_id if NakamaManager.session else ""

	for existing_id in _remote_nodes.keys():
		if not players.has(existing_id):
			if is_instance_valid(_remote_nodes[existing_id]):
				_remote_nodes[existing_id].queue_free()
			_remote_nodes.erase(existing_id)
			_remote_visuals.erase(existing_id)
			_remote_anim_players.erase(existing_id)
			_remote_last_anim.erase(existing_id)
			_target_positions.erase(existing_id)
			_target_rotations.erase(existing_id)
			_applied_appearance_hash.erase(existing_id)

	for user_id in players:
		if user_id == my_id:
			continue
		var info: Dictionary = players[user_id]
		var remote: Node3D = _ensure_remote_node(user_id, info)
		var label := remote.get_node_or_null("NameLabel") as Label3D
		if label:
			label.text = str(info.get("username", "Agente"))
		var app_raw = info.get("appearance", null)
		if typeof(app_raw) == TYPE_DICTIONARY and not app_raw.is_empty():
			var app_hash: int = _canonical_hash(app_raw)
			if _applied_appearance_hash.get(user_id, 0) != app_hash:
				_applied_appearance_hash[user_id] = app_hash
				_apply_remote_appearance(user_id, remote, app_raw)


func _apply_remote_appearance(user_id: String, remote: Node3D, raw: Dictionary) -> void:
	var visuals: Node3D = _remote_visuals.get(user_id)
	if not is_instance_valid(visuals):
		visuals = remote.get_node_or_null("Visuals") as Node3D
		if visuals == null:
			return
		_remote_visuals[user_id] = visuals

	var sp: String = str(raw.get("species_id", "human"))
	var bt: String = str(raw.get("body_type", "male"))
	var key := "%s_%s" % [sp, bt]
	var model := visuals.get_node_or_null("AdventurerModel") as Node3D
	if str(remote.get_meta("model_key", "")) != key and SPECIES_SCENES.has(key):
		var packed: PackedScene = _scene_cache.get(key)
		if packed == null:
			packed = load(SPECIES_SCENES[key]) as PackedScene
			if packed:
				_scene_cache[key] = packed
		if packed:
			var new_model := packed.instantiate() as Node3D
			if new_model:
				new_model.name = "AdventurerModel"
				new_model.rotation.y = PI
				if model:
					visuals.remove_child(model)
					model.queue_free()
				visuals.add_child(new_model)
				model = new_model
				remote.set_meta("model_key", key)
				_configure_remote_anim(remote, user_id)
	if model == null:
		return
	var decoded := raw.duplicate()
	for ck in ["skin_color", "hair_color", "suit_color", "pants_color", "boots_color", "backpack_color", "visor_color"]:
		if decoded.has(ck) and typeof(decoded[ck]) == TYPE_STRING:
			decoded[ck] = Color.html(str(decoded[ck]))
	CharacterAppearance.apply_to_model(model, decoded)


func _on_player_state_received(user_id: String, state: Dictionary) -> void:
	var my_id: String = NakamaManager.session.user_id if NakamaManager.session else ""
	if user_id.is_empty() or user_id == my_id:
		return
	if not _remote_nodes.has(user_id):
		var info: Dictionary = NakamaManager.players_in_match.get(user_id, {"username": "Aventurero"})
		_ensure_remote_node(user_id, info)
	var p = state.get("p", [])
	if typeof(p) == TYPE_ARRAY and p.size() == 3:
		var pos := Vector3(float(p[0]), float(p[1]), float(p[2]))
		var is_first_pos: bool = not _target_positions.has(user_id)
		_target_positions[user_id] = pos
		if is_first_pos and _remote_nodes.has(user_id) and is_instance_valid(_remote_nodes[user_id]):
			_remote_nodes[user_id].global_position = pos
	if state.has("r"):
		_target_rotations[user_id] = float(state["r"])
	if state.has("a"):
		_play_remote_anim(user_id, str(state["a"]))
