extends Control
## Gestor del minijuego MIND TEST (memoria, colores, símbolos y patrones con tiempo límite).

const PAD_DATA := [
	{"name": "SOL", "symbol": "☀", "base": Color(0.85, 0.65, 0.2), "lit": Color(1.0, 0.9, 0.35)},
	{"name": "HOJA", "symbol": "✿", "base": Color(0.22, 0.6, 0.32), "lit": Color(0.45, 0.95, 0.55)},
	{"name": "AGUA", "symbol": "≈", "base": Color(0.2, 0.55, 0.85), "lit": Color(0.45, 0.85, 1.0)},
	{"name": "CRISTAL", "symbol": "◆", "base": Color(0.55, 0.35, 0.78), "lit": Color(0.85, 0.65, 1.0)},
]

const ROUND_LENGTHS := [3, 4, 5]
const ROUND_TIME_LIMIT := 15.0

@onready var round_label: Label = $CenterContainer/Panel/Layout/HeaderRow/RoundLabel
@onready var timer_label: Label = $CenterContainer/Panel/Layout/HeaderRow/TimerLabel
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel
@onready var pad_buttons: Array[Button] = [
	$CenterContainer/Panel/Layout/PadsGrid/Pad0,
	$CenterContainer/Panel/Layout/PadsGrid/Pad1,
	$CenterContainer/Panel/Layout/PadsGrid/Pad2,
	$CenterContainer/Panel/Layout/PadsGrid/Pad3,
]
@onready var result_panel: PanelContainer = $ResultOverlay/ResultPanel
@onready var result_title: Label = $ResultOverlay/ResultPanel/Layout/TitleLabel
@onready var result_details: Label = $ResultOverlay/ResultPanel/Layout/DetailsLabel

var _rng := RandomNumberGenerator.new()
var _sequence: Array[int] = []
var _player_index: int = 0
var _current_round: int = 0
var _accepting_input: bool = false
var _time_left: float = ROUND_TIME_LIMIT
var _game_over: bool = false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_rng.randomize()
	result_panel.visible = false

	for i in range(pad_buttons.size()):
		var btn: Button = pad_buttons[i]
		btn.text = "%s\n%s" % [PAD_DATA[i]["symbol"], PAD_DATA[i]["name"]]
		btn.modulate = PAD_DATA[i]["base"]
		btn.pressed.connect(_on_pad_pressed.bind(i))

	_start_round(0)


func _process(delta: float) -> void:
	if _game_over or not _accepting_input:
		return

	_time_left -= delta
	timer_label.text = "Tiempo: %.1f s" % maxf(_time_left, 0.0)
	if _time_left <= 0.0:
		_finish_game(false, "¡Se acabó el tiempo!")


func _start_round(round_idx: int) -> void:
	_current_round = round_idx
	_player_index = 0
	_accepting_input = false
	_time_left = ROUND_TIME_LIMIT

	round_label.text = "Ronda %d / %d" % [_current_round + 1, ROUND_LENGTHS.size()]
	timer_label.text = "Tiempo: %.1f s" % _time_left
	status_label.text = "Observa la secuencia..."
	_set_pads_disabled(true)

	_sequence.clear()
	var seq_len: int = ROUND_LENGTHS[_current_round]
	for _i in range(seq_len):
		_sequence.append(_rng.randi_range(0, PAD_DATA.size() - 1))

	await _play_sequence()
	if _game_over:
		return

	_accepting_input = true
	_set_pads_disabled(false)
	status_label.text = "¡Tu turno! Repite el patrón (%d símbolos)" % seq_len


func _play_sequence() -> void:
	await get_tree().create_timer(0.6).timeout
	for pad_idx in _sequence:
		if _game_over or not is_inside_tree():
			return
		await _flash_pad(pad_idx, 0.42)
		if not is_inside_tree():
			return
		await get_tree().create_timer(0.18).timeout


func _flash_pad(pad_idx: int, duration: float) -> void:
	var btn: Button = pad_buttons[pad_idx]
	btn.modulate = PAD_DATA[pad_idx]["lit"]
	await get_tree().create_timer(duration).timeout
	if is_instance_valid(btn):
		btn.modulate = PAD_DATA[pad_idx]["base"]


func _set_pads_disabled(disabled: bool) -> void:
	for btn in pad_buttons:
		btn.disabled = disabled


func _on_pad_pressed(pad_idx: int) -> void:
	if not _accepting_input or _game_over:
		return

	_flash_pad(pad_idx, 0.18)

	if pad_idx != _sequence[_player_index]:
		_finish_game(false, "Patrón incorrecto en el paso %d." % (_player_index + 1))
		return

	_player_index += 1
	if _player_index >= _sequence.size():
		_accepting_input = false
		_set_pads_disabled(true)
		if _current_round + 1 < ROUND_LENGTHS.size():
			AudioManager.play_sfx("collect")
			status_label.text = "¡Correcto! Siguiente ronda..."
			await get_tree().create_timer(0.8).timeout
			if is_inside_tree() and not _game_over:
				_start_round(_current_round + 1)
		else:
			_finish_game(true, "¡Todas las secuencias completadas!")


func _finish_game(won: bool, reason: String) -> void:
	_game_over = true
	_accepting_input = false
	_set_pads_disabled(true)

	if won:
		AudioManager.play_sfx("victory")
		var reward: int = GameState.SCORE_REWARDS["minigame_win"]
		MissionManager.session_score += reward
		GameState.total_score += reward
		GameState.wins += 1
		GameState.matches_played += 1
		GameState.add_rewards(70, 35)
		GameState.record_match("PRUEBA DE RUNAS", true, reward)
		result_title.text = "¡MIND TEST SUPERADO!"
		result_details.text = "%s\nRecompensa: +%d puntos\nTotal acumulado: %d pts" % [
			reason,
			reward,
			GameState.total_score,
		]
	else:
		AudioManager.play_sfx("alert")
		GameState.matches_played += 1
		GameState.record_match("MIND TEST", false, 0)
		result_title.text = "PRUEBA FALLIDA"
		result_details.text = "%s\nLlegaste a la ronda %d de %d." % [
			reason,
			_current_round + 1,
			ROUND_LENGTHS.size(),
		]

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
