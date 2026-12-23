extends Node3D
## Sincroniza la posición del jugador local con Nakama y muestra a los demás jugadores de la sala.

const REMOTE_PLAYER_SCENE := preload("res://scenes/player/remote_player.tscn")
const SEND_INTERVAL := 0.08 # ~12.5 Hz (suave con lerp, ligero para Android y Render Free).
const POS_EPSILON := 0.02
const ROT_EPSILON := 0.02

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
var _remote_nodes: Dictionary = {} # user_id -> Node3D
var _target_positions: Dictionary = {} # user_id -> Vector3
var _target_rotations: Dictionary = {} # user_id -> float
var _applied_appearance_hash: Dictionary = {} # user_id -> int
var _send_timer: float = 0.0
var _last_sent_pos: Vector3 = Vector3(99999, 99999, 99999)
var _last_sent_rot: float = 99999.0


func _ready() -> void:
	_local_player = get_node_or_null(local_player_path) as CharacterBody3D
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
		var visuals := _local_player.get_node_or_null("Visuals") as Node3D
		var rot_y: float = visuals.rotation.y if visuals else 0.0
		# Solo envía paquete si el jugador se movió o giró (ahorra tráfico en Render Free / móvil).
		if pos.distance_to(_last_sent_pos) > POS_EPSILON or absf(angle_difference(rot_y, _last_sent_rot)) > ROT_EPSILON:
			_last_sent_pos = pos
			_last_sent_rot = rot_y
			NakamaManager.send_player_transform(pos, rot_y)

	for user_id in _remote_nodes:
		var node: Node3D = _remote_nodes[user_id]
		if _target_positions.has(user_id):
			node.global_position = node.global_position.lerp(_target_positions[user_id], 15.0 * delta)
		if _target_rotations.has(user_id):
			var visuals := node.get_node_or_null("Visuals") as Node3D
			if visuals:
				visuals.rotation.y = lerp_angle(visuals.rotation.y, _target_rotations[user_id], 15.0 * delta)


func _sync_player_list(players: Dictionary) -> void:
	var my_id: String = NakamaManager.session.user_id if NakamaManager.session else ""

	for existing_id in _remote_nodes.keys():
		if not players.has(existing_id):
			_remote_nodes[existing_id].queue_free()
			_remote_nodes.erase(existing_id)
			_target_positions.erase(existing_id)
			_target_rotations.erase(existing_id)
			_applied_appearance_hash.erase(existing_id)

	for user_id in players:
		if user_id == my_id:
			continue
		var remote: Node3D = _remote_nodes.get(user_id)
		if remote == null:
			remote = REMOTE_PLAYER_SCENE.instantiate()
			add_child(remote)
			_remote_nodes[user_id] = remote
		var label := remote.get_node_or_null("NameLabel") as Label3D
		if label:
			label.text = str(players[user_id].get("username", "Agente"))
		var app_raw = players[user_id].get("appearance", null)
		if typeof(app_raw) == TYPE_DICTIONARY and not app_raw.is_empty():
			var app_hash: int = str(app_raw).hash()
			if _applied_appearance_hash.get(user_id, 0) != app_hash:
				_applied_appearance_hash[user_id] = app_hash
				_apply_remote_appearance(remote, app_raw)


func _apply_remote_appearance(remote: Node3D, raw: Dictionary) -> void:
	var visuals := remote.get_node_or_null("Visuals") as Node3D
	if visuals == null:
		return
	var sp: String = str(raw.get("species_id", "human"))
	var bt: String = str(raw.get("body_type", "male"))
	var key := "%s_%s" % [sp, bt]
	var model := visuals.get_node_or_null("AdventurerModel") as Node3D
	if str(remote.get_meta("model_key", "")) != key and SPECIES_SCENES.has(key):
		var packed := load(SPECIES_SCENES[key]) as PackedScene
		if packed:
			if model:
				visuals.remove_child(model)
				model.queue_free()
			model = packed.instantiate() as Node3D
			model.name = "AdventurerModel"
			model.rotation.y = PI
			visuals.add_child(model)
			remote.set_meta("model_key", key)
	if model == null:
		return
	var decoded := raw.duplicate()
	for ck in ["skin_color", "hair_color", "suit_color", "pants_color", "boots_color", "backpack_color", "visor_color"]:
		if decoded.has(ck) and typeof(decoded[ck]) == TYPE_STRING:
			decoded[ck] = Color.html(str(decoded[ck]))
	CharacterAppearance.apply_to_model(model, decoded)


func _on_player_state_received(user_id: String, state: Dictionary) -> void:
	if not _remote_nodes.has(user_id):
		return
	var p = state.get("p", [])
	if typeof(p) == TYPE_ARRAY and p.size() == 3:
		_target_positions[user_id] = Vector3(float(p[0]), float(p[1]), float(p[2]))
	if state.has("r"):
		_target_rotations[user_id] = float(state["r"])
