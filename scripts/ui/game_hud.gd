extends CanvasLayer
## HUD minimalista de partida: objetivo, tiempo, puntuación de equipo, compañeros y misión.

@onready var timer_label: Label = $MarginContainer/VBox/TopPanel/TopBar/TimerLabel
@onready var score_label: Label = $MarginContainer/VBox/TopPanel/TopBar/ScoreLabel
@onready var team_label: Label = $MarginContainer/VBox/TopPanel/TopBar/TeamLabel
@onready var objective_label: Label = $MarginContainer/VBox/TopPanel/TopBar/ObjectiveLabel
@onready var mission_label: Label = $MarginContainer/VBox/MissionLabel

var elapsed_seconds: float = 0.0
var current_score: int = 0
var timer_running: bool = true


func _ready() -> void:
	if MissionManager.current_mission.is_empty():
		MissionManager.start_mode(MissionManager.current_mode)

	set_score(MissionManager.session_score)
	set_objective(MissionManager.get_mode_title())
	mission_label.text = "Misión: %s" % MissionManager.get_mission_hud_text()
	_refresh_team_count()

	MissionManager.mission_updated.connect(_on_mission_updated)
	MissionManager.clue_found.connect(_on_clue_found)
	MissionManager.mission_completed.connect(_on_mission_completed)
	NakamaManager.players_updated.connect(_on_players_updated)


func _process(delta: float) -> void:
	if not timer_running:
		return
	elapsed_seconds += delta
	var mins: int = int(elapsed_seconds) / 60
	var secs: int = int(elapsed_seconds) % 60
	timer_label.text = "%02d:%02d" % [mins, secs]


func set_score(new_score: int) -> void:
	current_score = new_score
	score_label.text = "Equipo: %d pts" % current_score


func set_objective(text: String) -> void:
	objective_label.text = text


func _refresh_team_count() -> void:
	var count: int = maxi(NakamaManager.players_in_match.size(), 1)
	team_label.text = "Equipo: %d" % count


func _on_players_updated(_players: Dictionary) -> void:
	_refresh_team_count()


func _on_mission_updated(text: String) -> void:
	mission_label.text = "Misión: %s" % text
	set_score(MissionManager.session_score)


func _on_clue_found(clue_text: String, points: int) -> void:
	set_score(MissionManager.session_score)
	set_objective("%s (+%d pts)" % [clue_text, points])


func _on_mission_completed(title: String, points: int) -> void:
	set_score(MissionManager.session_score)
	set_objective("¡Misión completada: %s! (+%d pts)" % [title, points])


func _on_menu_button_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
