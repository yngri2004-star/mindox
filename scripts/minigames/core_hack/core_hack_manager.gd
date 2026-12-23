extends Control
## Gestor del minijuego CORE HACK (circuitos, conexión de nodos y combinación).
## Puede jugarse en solitario o en equipo sincronizado por Nakama.

const CIRCUIT_TIME_LIMIT := 45.0

## Cada nodo tiene conexiones [Norte, Este, Sur, Oeste] en rotación 0.
const NODE_BASE_CONNECTIONS := [
	[false, true, true, false],  # 0: Esquina (E-S)
	[false, true, false, true],  # 1: Recto (E-O)
	[false, true, true, false],  # 2: Esquina (E-S)
	[true, false, true, false],  # 3: Recto (N-S)
	[true, true, true, false],   # 4: T (N-E-S)
	[true, false, true, false],  # 5: Recto (N-S)
	[true, true, false, false],  # 6: Esquina (N-E)
	[false, true, false, true],  # 7: Recto (E-O)
	[true, false, false, true],  # 8: Esquina (N-O)
]

const NODE_GLYPHS := ["┌─", "──", "─┐", "│ ", "├─", " │", "└─", "──", "─┘"]

@onready var timer_label: Label = $CenterContainer/Panel/Layout/HeaderRow/TimerLabel
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel
@onready var clue_label: Label = $CenterContainer/Panel/Layout/ClueLabel
@onready var code_input: LineEdit = $CenterContainer/Panel/Layout/CodeRow/CodeInput
@onready var hack_button: Button = $CenterContainer/Panel/Layout/CodeRow/HackButton
@onready var grid_buttons: Array[Button] = [
	$CenterContainer/Panel/Layout/CircuitGrid/Node0,
	$CenterContainer/Panel/Layout/CircuitGrid/Node1,
	$CenterContainer/Panel/Layout/CircuitGrid/Node2,
	$CenterContainer/Panel/Layout/CircuitGrid/Node3,
	$CenterContainer/Panel/Layout/CircuitGrid/Node4,
	$CenterContainer/Panel/Layout/CircuitGrid/Node5,
	$CenterContainer/Panel/Layout/CircuitGrid/Node6,
	$CenterContainer/Panel/Layout/CircuitGrid/Node7,
	$CenterContainer/Panel/Layout/CircuitGrid/Node8,
]
@onready var result_panel: PanelContainer = $ResultOverlay/ResultPanel
@onready var result_title: Label = $ResultOverlay/ResultPanel/Layout/TitleLabel
@onready var result_details: Label = $ResultOverlay/ResultPanel/Layout/DetailsLabel

var _rotations: Array[int] = [1, 1, 2, 1, 2, 0, 2, 1, 3]
var _circuit_solved: bool = false
var _target_code: String = "482"
var _time_left: float = CIRCUIT_TIME_LIMIT
var _game_over: bool = false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	result_panel.visible = false
	code_input.editable = false
	hack_button.disabled = true

	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var d1: int = rng.randi_range(2, 9)
	var d2: int = d1 + 1 if d1 < 9 else 1
	var d3: int = (d1 + d2) % 10
	_target_code = "%d%d%d" % [d1, d2, d3]
	clue_label.text = "Pista del núcleo: 1er dígito = %d | 2do = siguiente | 3ro = suma mod 10" % d1

	for i in range(grid_buttons.size()):
		grid_buttons[i].pressed.connect(_on_node_pressed.bind(i))

	_refresh_grid_visuals()


func _process(delta: float) -> void:
	if _game_over:
		return

	_time_left -= delta
	timer_label.text = "Tiempo: %.1f s" % maxf(_time_left, 0.0)
	if _time_left <= 0.0:
		_finish_game(false, "¡El sistema de seguridad bloqueó el núcleo!")


func _on_node_pressed(idx: int) -> void:
	if _game_over or _circuit_solved:
		return

	_rotations[idx] = (_rotations[idx] + 1) % 4
	_refresh_grid_visuals()

	if _is_circuit_connected():
		_circuit_solved = true
		AudioManager.play_sfx("collect")
		code_input.editable = true
		hack_button.disabled = false
		status_label.text = "¡Circuito conectado! Ingresa la clave de 3 dígitos."


func _refresh_grid_visuals() -> void:
	var connected: Array[bool] = _get_powered_nodes()
	for i in range(grid_buttons.size()):
		var btn: Button = grid_buttons[i]
		var rot_deg: int = _rotations[i] * 90
		var prefix: String = "[IN] " if i == 0 else ("[OUT] " if i == 8 else "")
		btn.text = "%s%s\n(%d°)" % [prefix, NODE_GLYPHS[i], rot_deg]
		btn.modulate = Color(0.95, 0.78, 0.25) if connected[i] else Color(0.65, 0.72, 0.8)


func _get_rotated_ports(idx: int) -> Array[bool]:
	var base: Array = NODE_BASE_CONNECTIONS[idx]
	var r: int = _rotations[idx]
	var out: Array[bool] = [false, false, false, false]
	for dir in range(4):
		out[(dir + r) % 4] = base[dir]
	return out


func _get_powered_nodes() -> Array[bool]:
	var visited: Array[bool] = []
	visited.resize(9)
	visited.fill(false)

	var queue: Array[int] = [0]
	visited[0] = true

	var offsets := [-3, 1, 3, -1] # N, E, S, O
	while not queue.is_empty():
		var curr: int = queue.pop_front()
		var ports: Array[bool] = _get_rotated_ports(curr)
		var row: int = curr / 3
		var col: int = curr % 3

		for dir in range(4):
			if not ports[dir]:
				continue
			if dir == 0 and row == 0:
				continue
			if dir == 1 and col == 2:
				continue
			if dir == 2 and row == 2:
				continue
			if dir == 3 and col == 0:
				continue

			var nxt: int = curr + offsets[dir]
			var opp_dir: int = (dir + 2) % 4
			var nxt_ports: Array[bool] = _get_rotated_ports(nxt)
			if nxt_ports[opp_dir] and not visited[nxt]:
				visited[nxt] = true
				queue.append(nxt)

	return visited


func _is_circuit_connected() -> bool:
	var powered: Array[bool] = _get_powered_nodes()
	return powered[8]


func _on_hack_button_pressed() -> void:
	if _game_over or not _circuit_solved:
		return

	if code_input.text.strip_edges() == _target_code:
		_finish_game(true, "¡Núcleo desbloqueado en %.1f s!" % (CIRCUIT_TIME_LIMIT - _time_left))
	else:
		status_label.text = "Código incorrecto. Revisa la pista del núcleo."


func _finish_game(won: bool, reason: String) -> void:
	_game_over = true
	code_input.editable = false
	hack_button.disabled = true

	if won:
		AudioManager.play_sfx("victory")
		var reward: int = GameState.SCORE_REWARDS["minigame_win"]
		MissionManager.session_score += reward
		GameState.total_score += reward
		GameState.wins += 1
		GameState.matches_played += 1
		GameState.add_rewards(75, 35)
		GameState.record_match("MECANISMO ANTIGUO", true, reward)
		result_title.text = "¡CORE HACK COMPLETADO!"
		result_details.text = "%s\nRecompensa: +%d puntos\nTotal acumulado: %d pts" % [
			reason,
			reward,
			GameState.total_score,
		]
	else:
		AudioManager.play_sfx("alert")
		GameState.matches_played += 1
		GameState.record_match("CORE HACK", false, 0)
		result_title.text = "HACKEO FALLIDO"
		result_details.text = reason

	result_panel.visible = true


func _on_retry_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_arena_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
