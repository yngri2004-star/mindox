extends Node
## Gestor central de Modos de Juego, Misiones Secretas y Pistas de MINDOX.
## Se registra como Autoload para que cualquier escenario o minijuego pueda consultarlo.

signal mission_updated(mission_text: String)
signal clue_found(clue_text: String, points_awarded: int)
signal mission_completed(mission_title: String, points_awarded: int)

const GAME_MODES := {
	"RUSH": {
		"title": "MODO RUSH",
		"description": "Competencia rápida por puntos en minijuegos consecutivos.",
		"entry_scene": "res://scenes/minigames/neon_race/neon_race.tscn",
	},
	"INFILTRADO": {
		"title": "MODO INFILTRADO",
		"description": "Cumple misiones secretas, busca pistas en NEXUS ARENA y descubre al infiltrado.",
		"entry_scene": "res://scenes/environments/nexus_arena.tscn",
	},
	"MENTAL": {
		"title": "MODO MENTAL",
		"description": "Desafíos de memoria, lógica, secuencias y hackeo mental.",
		"entry_scene": "res://scenes/minigames/mind_test/mind_test.tscn",
	},
	"SUPERVIVENCIA": {
		"title": "MODO SUPERVIVENCIA",
		"description": "Supera obstáculos, trampas láser y resiste hasta el final.",
		"entry_scene": "res://scenes/minigames/neon_race/neon_race.tscn",
	},
}

const SECRET_MISSIONS := [
	{
		"id": "team_data",
		"title": "Sincroniza 2 terminales de datos para tu equipo",
		"role": "ALIADO",
		"target_count": 2,
	},
	{
		"id": "infiltrator_hack",
		"title": "Sabotea el nodo oculto de NEXUS ARENA sin alertar",
		"role": "INFILTRADO",
		"target_count": 1,
	},
]

var current_mode: String = "INFILTRADO"
var current_mission: Dictionary = {}
var mission_progress: int = 0
var mission_done: bool = false
var session_score: int = 0
var clues_collected: Array[String] = []


func start_mode(mode_key: String) -> void:
	if GAME_MODES.has(mode_key):
		current_mode = mode_key
	else:
		current_mode = "RUSH"

	session_score = 0
	clues_collected.clear()
	_assign_secret_mission()


func _assign_secret_mission() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	if current_mode == "INFILTRADO":
		current_mission = SECRET_MISSIONS[rng.randi_range(0, SECRET_MISSIONS.size() - 1)].duplicate()
	else:
		current_mission = SECRET_MISSIONS[0].duplicate()

	mission_progress = 0
	mission_done = false
	mission_updated.emit(get_mission_hud_text())


func get_mode_title() -> String:
	return str(GAME_MODES.get(current_mode, {}).get("title", "MINDOX"))


func get_mission_hud_text() -> String:
	if current_mission.is_empty():
		return "Sin misión asignada"
	if mission_done:
		return "[COMPLETADA] %s" % current_mission["title"]
	var target: int = int(current_mission.get("target_count", 1))
	return "[%s] %s (%d/%d)" % [
		current_mission.get("role", "AGENTE"),
		current_mission.get("title", ""),
		mission_progress,
		target,
	]


func register_clue(clue_id: String, clue_message: String) -> void:
	if clues_collected.has(clue_id):
		return
	clues_collected.append(clue_id)

	var pts: int = GameState.SCORE_REWARDS["find_clue"]
	session_score += pts
	GameState.total_score += pts
	GameState.save_data()
	clue_found.emit(clue_message, pts)


func advance_secret_mission(required_role: String = "") -> void:
	if current_mission.is_empty() or mission_done:
		return
	if not required_role.is_empty() and current_mission.get("role", "") != required_role:
		return

	mission_progress += 1
	var target: int = int(current_mission.get("target_count", 1))
	if mission_progress >= target:
		mission_done = true
		var pts: int = GameState.SCORE_REWARDS["secret_mission"]
		session_score += pts
		GameState.total_score += pts
		GameState.save_data()
		mission_completed.emit(str(current_mission["title"]), pts)

	mission_updated.emit(get_mission_hud_text())
