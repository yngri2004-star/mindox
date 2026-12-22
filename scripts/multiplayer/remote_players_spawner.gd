extends Node3D
## Sincroniza la posición del jugador local con Nakama y muestra a los demás jugadores de la sala.

const REMOTE_PLAYER_SCENE := preload("res://scenes/player/remote_player.tscn")
const SEND_INTERVAL := 0.05 # 20 actualizaciones por segundo.

@export var local_player_path: NodePath = NodePath("../Player")

var _local_player: CharacterBody3D = null
var _remote_nodes: Dictionary = {} # user_id -> Node3D
var _target_positions: Dictionary = {} # user_id -> Vector3
var _target_rotations: Dictionary = {} # user_id -> float
var _send_timer: float = 0.0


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
		var visuals := _local_player.get_node_or_null("Visuals") as Node3D
		var rot_y: float = visuals.rotation.y if visuals else 0.0
		NakamaManager.send_player_transform(_local_player.global_position, rot_y)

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

	for user_id in players:
		if user_id == my_id or _remote_nodes.has(user_id):
			continue
		var remote: Node3D = REMOTE_PLAYER_SCENE.instantiate()
		add_child(remote)
		var label := remote.get_node_or_null("NameLabel") as Label3D
		if label:
			label.text = str(players[user_id].get("username", "Agente"))
		_remote_nodes[user_id] = remote


func _on_player_state_received(user_id: String, state: Dictionary) -> void:
	if not _remote_nodes.has(user_id):
		return
	var p = state.get("p", [])
	if typeof(p) == TYPE_ARRAY and p.size() == 3:
		_target_positions[user_id] = Vector3(float(p[0]), float(p[1]), float(p[2]))
	if state.has("r"):
		_target_rotations[user_id] = float(state["r"])
