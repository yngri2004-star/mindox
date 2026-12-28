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
signal chat_message_received(sender_name: String, message: String)
signal minigame_vote_received(scene_path: String, title: String, proposer: String)

const DEFAULT_SERVER_KEY := "7e5a8b3593f2ccdf118add041184228f"
const DEFAULT_PORT := 7350
const MAX_CHAT_HISTORY := 30
const MAX_CHAT_LENGTH := 140
const CHAT_COOLDOWN_SEC := 0.8

const OP_PLAYER_TRANSFORM := 1
const OP_TEAM_ASSIGN := 2
const OP_START_MATCH := 3
const OP_PLAYER_META := 4
const OP_EXPEDITION_EVENT := 5
const OP_PLAYER_APPEARANCE := 6
const OP_CHAT_MESSAGE := 7
const OP_MINIGAME_VOTE := 8

var server_host: String = "https://mindox-nakama.onrender.com"
var client: NakamaClient = null
var session: NakamaSession = null
var socket: NakamaSocket = null

var current_match_id: String = ""
var players_in_match: Dictionary = {} # user_id -> { "username": String, "team": int, "ready": bool, "role": String }
var my_team: int = 0
var my_ready: bool = false
var chat_history: Array[Dictionary] = [] # Efímero en RAM: se borra al salir o desconectar.
var _matchmaker_ticket: String = ""
var _last_chat_sent_msec: int = 0
var _warmup_started: bool = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and socket != null:
		if not current_match_id.is_empty():
			socket.leave_match_async(current_match_id)
		socket.close()
		chat_history.clear()


## Despierta el servidor en segundo plano (útil en Render Free).
func warmup_server() -> void:
	if _warmup_started:
		return
	_warmup_started = true
	var url: String = server_host.strip_edges().trim_suffix("/")
	if not url.begins_with("http://") and not url.begins_with("https://"):
		return
	var req := HTTPRequest.new()
	req.timeout = 60.0
	add_child(req)
	req.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray) -> void:
		if is_instance_valid(req):
			req.queue_free()
	)
	req.request(url + "/healthcheck")


## Autenticación por usuario y contraseña (sin pedir correo en la UI).
func authenticate_username(username: String, password: String, create_account: bool) -> void:
	var clean_user: String = username.strip_edges()
	var internal_email: String = "%s@mindox.game" % clean_user.to_lower()
	await authenticate_email(internal_email, password, clean_user, create_account)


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
		var low: String = msg.to_lower()
		if create_account and (low.contains("already") or low.contains("exists") or low.contains("duplicate") or low.contains("in use")):
			msg = "Ese usuario ya existe. Elige otro nombre o inicia sesión."
		elif not create_account and (low.contains("invalid") or low.contains("not found") or low.contains("credential")):
			msg = "Usuario o contraseña incorrectos."
		elif msg.is_empty():
			msg = "No se pudo conectar al servidor. Intenta de nuevo en unos segundos."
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
	chat_history.clear()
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
	chat_history.clear()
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


func send_player_transform(pos: Vector3, rot_y: float, anim_name: String = "idle") -> void:
	if socket == null or current_match_id.is_empty():
		return
	var payload := JSON.stringify({
		"p": [snappedf(pos.x, 0.01), snappedf(pos.y, 0.01), snappedf(pos.z, 0.01)],
		"r": snappedf(rot_y, 0.01),
		"a": anim_name,
	})
	socket.send_match_state_async(current_match_id, OP_PLAYER_TRANSFORM, payload)


func send_expedition_event(event_name: String, item_id: String) -> void:
	if socket == null or current_match_id.is_empty():
		return
	var payload := JSON.stringify({"event": event_name, "id": item_id})
	socket.send_match_state_async(current_match_id, OP_EXPEDITION_EVENT, payload)


## Chat en tiempo real efímero: Nakama solo reenvía el paquete (0 bytes guardados en BD).
func send_chat_message(raw_text: String) -> bool:
	if socket == null or current_match_id.is_empty():
		return false
	var cleaned: String = raw_text.strip_edges().substr(0, MAX_CHAT_LENGTH)
	if cleaned.is_empty():
		return false
	var now_msec: int = Time.get_ticks_msec()
	if now_msec - _last_chat_sent_msec < int(CHAT_COOLDOWN_SEC * 1000.0):
		return false
	_last_chat_sent_msec = now_msec

	var sender_name: String = session.username if (session != null and not session.username.is_empty()) else GameState.player_name
	var payload := JSON.stringify({"name": sender_name, "msg": cleaned})
	socket.send_match_state_async(current_match_id, OP_CHAT_MESSAGE, payload)
	_append_chat_message(sender_name, cleaned)
	return true


func _append_chat_message(sender_name: String, msg: String) -> void:
	chat_history.append({"name": sender_name, "msg": msg})
	if chat_history.size() > MAX_CHAT_HISTORY:
		chat_history.remove_at(0)
	chat_message_received.emit(sender_name, msg)


## Propone un minijuego a todos los jugadores en la misma isla.
func propose_minigame(scene_path: String, title: String) -> void:
	if socket == null or current_match_id.is_empty():
		return
	var proposer: String = session.username if (session != null and not session.username.is_empty()) else GameState.player_name
	var payload := JSON.stringify({
		"scene": scene_path,
		"title": title,
		"by": proposer,
	})
	socket.send_match_state_async(current_match_id, OP_MINIGAME_VOTE, payload)
	minigame_vote_received.emit(scene_path, title, proposer)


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
		OP_CHAT_MESSAGE:
			var cname: String = str(data.get("name", "Aventurero"))
			var cmsg: String = str(data.get("msg", "")).substr(0, MAX_CHAT_LENGTH)
			if not cmsg.is_empty():
				_append_chat_message(cname, cmsg)
		OP_MINIGAME_VOTE:
			if data.has("scene"):
				minigame_vote_received.emit(
					str(data["scene"]),
					str(data.get("title", "Minijuego")),
					str(data.get("by", "Equipo"))
				)
