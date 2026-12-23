extends Node
## Gestor central de red y multijugador online con Nakama.
## Maneja autenticación real, sockets WebSocket, salas por código, equipos y sincronización.

signal auth_succeeded
signal auth_failed(reason: String)
signal socket_connected
signal socket_closed
signal match_joined(match_id: String)
signal match_error(reason: String)
signal players_updated(players: Dictionary)
signal match_started(scene_path: String)
signal player_state_received(user_id: String, state: Dictionary)
signal matchmaking_status(searching: bool, message: String)
signal expedition_event_received(event_data: Dictionary)

const DEFAULT_SERVER_KEY := "defaultkey"
const DEFAULT_PORT := 7350

const OP_PLAYER_TRANSFORM := 1
const OP_TEAM_ASSIGN := 2
const OP_START_MATCH := 3
const OP_PLAYER_META := 4
const OP_EXPEDITION_EVENT := 5
const OP_PLAYER_APPEARANCE := 6

var server_host: String = "127.0.0.1"
var client: NakamaClient = null
var session: NakamaSession = null
var socket: NakamaSocket = null

var current_match_id: String = ""
var players_in_match: Dictionary = {} # user_id -> { "username": String, "team": int, "ready": bool, "role": String }
var my_team: int = 0
var my_ready: bool = false
var _matchmaker_ticket: String = ""


func _ensure_client() -> void:
	var raw_host: String = server_host.strip_edges().trim_suffix("/")
	var scheme: String = "http"
	var port: int = DEFAULT_PORT
	var host: String = raw_host

	if raw_host.begins_with("https://"):
		scheme = "https"
		port = 443
		host = raw_host.trim_prefix("https://").split("/")[0]
	elif raw_host.begins_with("http://"):
		scheme = "http"
		port = DEFAULT_PORT
		host = raw_host.trim_prefix("http://").split("/")[0]

	if client == null or client.host != host or client.scheme != scheme or client.port != port:
		client = Nakama.create_client(DEFAULT_SERVER_KEY, host, port, scheme)


func authenticate_email(email: String, password: String, username: String, create_account: bool) -> void:
	_ensure_client()
	var result: NakamaSession = await client.authenticate_email_async(email, password, username, create_account)
	if result.is_exception():
		var msg: String = result.get_exception().message
		if msg.is_empty():
			msg = "No se pudo conectar al servidor Nakama (%s:%d)." % [server_host, DEFAULT_PORT]
		auth_failed.emit(msg)
		return

	session = result
	if not session.username.is_empty():
		GameState.player_name = session.username
		GameState.save_data()

	await _connect_socket()
	auth_succeeded.emit()


func _connect_socket() -> void:
	if session == null:
		return
	if socket != null:
		socket.close()

	socket = Nakama.create_socket_from(client)
	socket.connected.connect(_on_socket_connected)
	socket.closed.connect(_on_socket_closed)
	socket.received_error.connect(_on_socket_error)
	socket.received_match_presence.connect(_on_match_presence)
	socket.received_match_state.connect(_on_match_state)
	socket.received_matchmaker_matched.connect(_on_matchmaker_matched)

	var conn: NakamaAsyncResult = await socket.connect_async(session)
	if conn.is_exception():
		auth_failed.emit("Error al abrir WebSocket: " + conn.get_exception().message)


func _on_socket_error(err) -> void:
	push_warning("Nakama socket error: %s" % str(err))


func _ensure_socket_ready() -> bool:
	if session == null or session.is_expired():
		match_error.emit("Tu sesión expiró. Inicia sesión de nuevo.")
		return false
	if socket == null or not socket.is_connected_to_host():
		await _connect_socket()
	return socket != null and socket.is_connected_to_host()


func _on_socket_connected() -> void:
	socket_connected.emit()


func _on_socket_closed() -> void:
	current_match_id = ""
	players_in_match.clear()
	socket_closed.emit()


func create_room() -> void:
	if not await _ensure_socket_ready():
		match_error.emit("No se pudo conectar el socket con Nakama.")
		return

	var res = await socket.create_match_async()
	if res.is_exception():
		match_error.emit(res.get_exception().message)
		return

	_enter_match(res)


func join_room(match_id: String) -> void:
	if not await _ensure_socket_ready():
		match_error.emit("No se pudo conectar el socket con Nakama.")
		return

	var cleaned: String = match_id.strip_edges().replace("\n", "").replace("\r", "")
	if cleaned.is_empty():
		match_error.emit("Ingresa un código de sala válido.")
		return

	var res = await socket.join_match_async(cleaned)
	if res.is_exception():
		match_error.emit(res.get_exception().message)
		return

	_enter_match(res)


func leave_room() -> void:
	if socket != null and not current_match_id.is_empty():
		await socket.leave_match_async(current_match_id)
	current_match_id = ""
	players_in_match.clear()
	players_updated.emit(players_in_match)


func _enter_match(match_obj) -> void:
	current_match_id = match_obj.match_id
	_matchmaker_ticket = ""
	my_ready = false
	players_in_match.clear()

	if session != null:
		players_in_match[session.user_id] = {
			"username": session.username if not session.username.is_empty() else GameState.player_name,
			"team": my_team,
			"ready": my_ready,
			"role": MissionManager.selected_role,
			"appearance": get_local_appearance_payload(),
		}

	for presence in match_obj.presences:
		if not players_in_match.has(presence.user_id):
			players_in_match[presence.user_id] = {
				"username": presence.username,
				"team": players_in_match.size() % 2,
				"ready": false,
				"role": "Libre",
			}

	match_joined.emit(current_match_id)
	players_updated.emit(players_in_match)
	_broadcast_team_state()
	_broadcast_player_meta()
	broadcast_appearance()


func start_matchmaking() -> void:
	if not await _ensure_socket_ready():
		matchmaking_status.emit(false, "Sin conexión activa con Nakama.")
		return

	var max_players: int = MissionManager.selected_team_size
	if MissionManager.selected_match_format == "VERSUS":
		max_players *= 2

	var ticket_res = await socket.add_matchmaker_async("*", 2, max_players)
	if ticket_res.is_exception():
		matchmaking_status.emit(false, ticket_res.get_exception().message)
		return

	_matchmaker_ticket = ticket_res.ticket
	matchmaking_status.emit(true, "Buscando compañeros (2-%d jugadores)..." % max_players)


func cancel_matchmaking() -> void:
	if socket != null and not _matchmaker_ticket.is_empty():
		await socket.remove_matchmaker_async(_matchmaker_ticket)
	_matchmaker_ticket = ""
	matchmaking_status.emit(false, "Búsqueda cancelada.")


func _on_matchmaker_matched(matched) -> void:
	_matchmaker_ticket = ""
	matchmaking_status.emit(false, "¡Equipo encontrado! Entrando a sala...")
	var res = await socket.join_matched_async(matched)
	if res.is_exception():
		match_error.emit(res.get_exception().message)
		return
	_enter_match(res)


func toggle_my_team() -> void:
	my_team = 1 - my_team
	if session != null and players_in_match.has(session.user_id):
		players_in_match[session.user_id]["team"] = my_team
		players_updated.emit(players_in_match)
		_broadcast_team_state()


func toggle_my_ready() -> void:
	my_ready = not my_ready
	if session != null and players_in_match.has(session.user_id):
		players_in_match[session.user_id]["ready"] = my_ready
		players_updated.emit(players_in_match)
		_broadcast_player_meta()


func _broadcast_team_state() -> void:
	if socket == null or current_match_id.is_empty():
		return
	var payload := JSON.stringify({"team": my_team})
	await socket.send_match_state_async(current_match_id, OP_TEAM_ASSIGN, payload)


func get_local_appearance_payload() -> Dictionary:
	return {
		"species_id": GameState.species_id,
		"body_type": GameState.body_type,
		"body_build": GameState.body_build,
		"top_style": GameState.top_style,
		"suit_color": GameState.suit_color.to_html(false),
		"pants_style": GameState.pants_style,
		"pants_color": GameState.pants_color.to_html(false),
		"boots_style": GameState.boots_style,
		"boots_color": GameState.boots_color.to_html(false),
		"skin_color": GameState.skin_color.to_html(false),
		"hair_style": GameState.hair_style,
		"hair_color": GameState.hair_color.to_html(false),
		"face_expression": GameState.face_expression,
		"accessory_id": GameState.accessory_id,
		"face_acc_id": GameState.face_acc_id,
		"neck_id": GameState.neck_id,
		"hands_id": GameState.hands_id,
		"waist_id": GameState.waist_id,
		"back_extra_id": GameState.back_extra_id,
		"pet_id": GameState.pet_id,
		"backpack_enabled": GameState.backpack_enabled,
		"backpack_style": GameState.backpack_style,
		"backpack_color": GameState.backpack_color.to_html(false),
		"visor_color": GameState.visor_color.to_html(false),
		"profession_id": GameState.profession_id,
	}


func _broadcast_player_meta() -> void:
	if socket == null or current_match_id.is_empty():
		return
	var payload := JSON.stringify({
		"ready": my_ready,
		"role": MissionManager.selected_role,
		"appearance": get_local_appearance_payload(),
	})
	await socket.send_match_state_async(current_match_id, OP_PLAYER_META, payload)


func broadcast_appearance() -> void:
	if socket == null or current_match_id.is_empty():
		return
	var compact := _build_compact_appearance()
	if session != null and players_in_match.has(session.user_id):
		players_in_match[session.user_id]["appearance"] = compact
	var payload := JSON.stringify(compact)
	socket.send_match_state_async(current_match_id, OP_PLAYER_APPEARANCE, payload)


func _build_compact_appearance() -> Dictionary:
	return get_local_appearance_payload()


func start_online_match(scene_path: String) -> void:
	if socket == null or current_match_id.is_empty():
		return
	var payload := JSON.stringify({"scene": scene_path})
	await socket.send_match_state_async(current_match_id, OP_START_MATCH, payload)
	match_started.emit(scene_path)


func send_player_transform(pos: Vector3, rot_y: float) -> void:
	if socket == null or current_match_id.is_empty():
		return
	var payload := JSON.stringify({
		"p": [pos.x, pos.y, pos.z],
		"r": rot_y,
	})
	socket.send_match_state_async(current_match_id, OP_PLAYER_TRANSFORM, payload)


func send_expedition_event(event_name: String, item_id: String) -> void:
	if socket == null or current_match_id.is_empty():
		return
	var payload := JSON.stringify({"event": event_name, "id": item_id})
	socket.send_match_state_async(current_match_id, OP_EXPEDITION_EVENT, payload)


func _on_match_presence(presence_event) -> void:
	for joined in presence_event.joins:
		if not players_in_match.has(joined.user_id):
			players_in_match[joined.user_id] = {
				"username": joined.username,
				"team": players_in_match.size() % 2,
				"ready": false,
				"role": "Libre",
			}
	for left in presence_event.leaves:
		players_in_match.erase(left.user_id)

	players_updated.emit(players_in_match)
	_broadcast_team_state()
	_broadcast_player_meta()
	broadcast_appearance()


func _on_match_state(state_event) -> void:
	var sender_id: String = state_event.presence.user_id if state_event.presence else ""
	var data = JSON.parse_string(state_event.data)
	if typeof(data) != TYPE_DICTIONARY:
		return

	match state_event.op_code:
		OP_TEAM_ASSIGN:
			if players_in_match.has(sender_id) and data.has("team"):
				players_in_match[sender_id]["team"] = int(data["team"])
				players_updated.emit(players_in_match)
		OP_PLAYER_META:
			if players_in_match.has(sender_id):
				if data.has("ready"):
					players_in_match[sender_id]["ready"] = bool(data["ready"])
				if data.has("role"):
					players_in_match[sender_id]["role"] = str(data["role"])
				if data.has("appearance") and typeof(data["appearance"]) == TYPE_DICTIONARY:
					players_in_match[sender_id]["appearance"] = data["appearance"]
				players_updated.emit(players_in_match)
		OP_START_MATCH:
			if data.has("scene"):
				match_started.emit(str(data["scene"]))
		OP_PLAYER_TRANSFORM:
			player_state_received.emit(sender_id, data)
		OP_EXPEDITION_EVENT:
			expedition_event_received.emit(data)
		OP_PLAYER_APPEARANCE:
			if players_in_match.has(sender_id):
				players_in_match[sender_id]["appearance"] = data
				players_updated.emit(players_in_match)
