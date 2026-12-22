extends Node
## Gestor central de Aventuras, Equipos Flexibles (2-5), Roles y Misiones de MINDOX.

signal mission_updated(mission_text: String)
signal clue_found(clue_text: String, points_awarded: int)
signal mission_completed(mission_title: String, points_awarded: int)

const ROLES := [
	"Libre (Sin rol fijo)",
	"Explorador",
	"Constructor",
	"Estratega",
	"Recolector",
	"Apoyo",
]

const GAME_MODES := {
	"EXPEDICION": {
		"title": "EXPEDICIÓN",
		"description": "Explora mundos fantásticos, recolecta recursos y cruza la meta en equipo.",
		"duration": "10-15 min",
		"team_range": "2-5 jugadores",
		"type": "Cooperativo",
		"entry_scene": "res://scenes/worlds/islas_celestiales.tscn",
	},
	"CONSTRUYE_CONQUISTA": {
		"title": "CONSTRUYE Y CONQUISTA",
		"description": "Reúne materiales, repara puentes antiguos y compite por objetivos.",
		"duration": "10-15 min",
		"team_range": "2-5 jugadores",
		"type": "2 Equipos",
		"entry_scene": "res://scenes/worlds/islas_celestiales.tscn",
	},
	"MISION_RESCATE": {
		"title": "MISIÓN RESCATE",
		"description": "Encuentra personajes perdidos, transporta reliquias y ponlos a salvo.",
		"duration": "10-12 min",
		"team_range": "2-5 jugadores",
		"type": "Cooperativo",
		"entry_scene": "res://scenes/worlds/islas_celestiales.tscn",
	},
	"CAZA_TESORO": {
		"title": "CAZA DEL TESORO",
		"description": "Sigue pistas ocultas por las islas y descubre cofres dorados.",
		"duration": "10-15 min",
		"team_range": "2-5 jugadores",
		"type": "Cooperativo / 2 Equipos",
		"entry_scene": "res://scenes/worlds/islas_celestiales.tscn",
	},
	"DESAFIO_AVENTURA": {
		"title": "DESAFÍO DE AVENTURA",
		"description": "Carreras, saltos, memoria rúnica y pruebas de coordinación.",
		"duration": "8-12 min",
		"team_range": "2-5 jugadores",
		"type": "Competitivo",
		"entry_scene": "res://scenes/minigames/neon_race/neon_race.tscn",
	},
	"EL_MISTERIO": {
		"title": "EL MISTERIO",
		"description": "Misiones secretas, pistas en el mapa y objetivos ocultos.",
		"duration": "10-15 min",
		"team_range": "3-5 jugadores",
		"type": "Deducción / Equipos",
		"entry_scene": "res://scenes/environments/nexus_arena.tscn",
	},
}

const SECRET_MISSIONS := [
	{
		"id": "team_data",
		"title": "Activa 2 cristales antiguos para tu equipo",
		"role": "ALIADO",
		"target_count": 2,
	},
	{
		"id": "infiltrator_hack",
		"title": "Altera el sello oculto del santuario sin ser descubierto",
		"role": "INFILTRADO",
		"target_count": 1,
	},
]

var current_mode: String = "EXPEDICION"
var selected_team_size: int = 2
var selected_match_format: String = "COOP" # "COOP" o "VERSUS"
var selected_role: String = ROLES[0]

var current_mission: Dictionary = {}
var mission_progress: int = 0
var mission_done: bool = false
var session_score: int = 0
var clues_collected: Array[String] = []


func start_mode(mode_key: String) -> void:
	if GAME_MODES.has(mode_key):
		current_mode = mode_key
	else:
		current_mode = "EXPEDICION"

	session_score = 0
	clues_collected.clear()
	_assign_secret_mission()


func _assign_secret_mission() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	if current_mode == "EL_MISTERIO":
		current_mission = SECRET_MISSIONS[rng.randi_range(0, SECRET_MISSIONS.size() - 1)].duplicate()
	else:
		current_mission = SECRET_MISSIONS[0].duplicate()

	mission_progress = 0
	mission_done = false
	mission_updated.emit(get_mission_hud_text())


func get_mode_title() -> String:
	return str(GAME_MODES.get(current_mode, {}).get("title", "MINDOX"))


func get_entry_scene() -> String:
	return str(GAME_MODES.get(current_mode, {}).get("entry_scene", "res://scenes/environments/nexus_arena.tscn"))


func get_mission_hud_text() -> String:
	if current_mission.is_empty():
		return "Sin misión asignada"
	if mission_done:
		return "[COMPLETADA] %s" % current_mission["title"]
	var target: int = int(current_mission.get("target_count", 1))
	return "[%s] %s (%d/%d)" % [
		current_mission.get("role", "AVENTURERO"),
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
	GameState.add_rewards(30, 15)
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
		GameState.add_rewards(80, 40)
		mission_completed.emit(str(current_mission["title"]), pts)

	mission_updated.emit(get_mission_hud_text())
