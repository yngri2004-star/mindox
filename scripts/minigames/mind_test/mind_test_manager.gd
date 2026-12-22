extends Control
## Gestor del minijuego MIND TEST (memoria, colores, símbolos y patrones con tiempo límite).

const PAD_DATA := [
	{"name": "CIAN", "symbol": "△", "base": Color(0.0, 0.45, 0.6), "lit": Color(0.1, 0.95, 1.0)},
	{"name": "MORADO", "symbol": "◇", "base": Color(0.35, 0.15, 0.55), "lit": Color(0.8, 0.35, 1.0)},
	{"name": "VERDE", "symbol": "○", "base": Color(0.08, 0.45, 0.3), "lit": Color(0.2, 1.0, 0.6)},
	{"name": "ÁMBAR", "symbol": "□", "base": Color(0.55, 0.35, 0.08), "lit": Color(1.0, 0.8, 0.2)},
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
		if _game_over:
			return
		await _flash_pad(pad_idx, 0.42)
		await get_tree().create_timer(0.18).timeout


func _flash_pad(pad_idx: int, duration: float) -> void:
	var btn: Button = pad_buttons[pad_idx]
	btn.modulate = PAD_DATA[pad_idx]["lit"]
	await get_tree().create_timer(duration).timeout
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
			status_label.text = "¡Correcto! Siguiente ronda..."
			await get_tree().create_timer(0.8).timeout
			_start_round(_current_round + 1)
		else:
			_finish_game(true, "¡Todas las secuencias completadas!")


func _finish_game(won: bool, reason: String) -> void:
	_game_over = true
	_accepting_input = false
	_set_pads_disabled(true)

	if won:
		var reward: int = GameState.SCORE_REWARDS["minigame_win"]
		GameState.total_score += reward
		GameState.wins += 1
		GameState.matches_played += 1
		GameState.record_match("MIND TEST", true, reward)
		result_title.text = "¡MIND TEST SUPERADO!"
		result_details.text = "%s\nRecompensa: +%d puntos\nTotal acumulado: %d pts" % [
			reason,
			reward,
			GameState.total_score,
		]
	else:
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
	get_tree().reload_current_scene()


func _on_arena_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/environments/nexus_arena.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
