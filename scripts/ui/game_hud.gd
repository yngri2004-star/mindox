extends CanvasLayer
## Interfaz en partida (HUD): muestra modo, tiempo, puntuación y botón de salida al menú.

@onready var timer_label: Label = $MarginContainer/TopBar/TimerLabel
@onready var score_label: Label = $MarginContainer/TopBar/ScoreLabel
@onready var objective_label: Label = $MarginContainer/TopBar/ObjectiveLabel
@onready var mission_label: Label = $MissionLabel

var elapsed_seconds: float = 0.0
var current_score: int = 0
var timer_running: bool = true


func _ready() -> void:
	if MissionManager.current_mission.is_empty():
		MissionManager.start_mode(MissionManager.current_mode)

	set_score(MissionManager.session_score)
	set_objective(MissionManager.get_mode_title())
	mission_label.text = "Misión: %s" % MissionManager.get_mission_hud_text()

	MissionManager.mission_updated.connect(_on_mission_updated)
	MissionManager.clue_found.connect(_on_clue_found)
	MissionManager.mission_completed.connect(_on_mission_completed)


func _on_mission_updated(text: String) -> void:
	mission_label.text = "Misión: %s" % text
	set_score(MissionManager.session_score)


func _on_clue_found(clue_text: String, points: int) -> void:
	set_score(MissionManager.session_score)
	set_objective("%s (+%d pts)" % [clue_text, points])


func _on_mission_completed(title: String, points: int) -> void:
	set_score(MissionManager.session_score)
	set_objective("¡Misión completada: %s! (+%d pts)" % [title, points])


func _process(delta: float) -> void:
	if not timer_running:
		return
	elapsed_seconds += delta
	var mins: int = int(elapsed_seconds) / 60
	var secs: int = int(elapsed_seconds) % 60
	timer_label.text = "Tiempo %02d:%02d" % [mins, secs]


func set_score(new_score: int) -> void:
	current_score = new_score
	score_label.text = "Puntos: %d" % current_score


func set_objective(text: String) -> void:
	objective_label.text = "Objetivo: %s" % text


func _on_menu_button_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
