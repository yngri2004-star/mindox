extends Node
## Estado global y configuración local provisional de MINDOX.
## Se carga automáticamente al iniciar el juego (Autoload).

const SAVE_PATH := "user://mindox_save.cfg"

## Valores centrales de puntuación (fáciles de ajustar desde un único lugar).
const SCORE_REWARDS := {
	"minigame_win": 100,
	"secret_mission": 150,
	"find_clue": 50,
	"help_team": 30,
	"special_round": 200,
}

var player_name: String = "Agente"
var total_score: int = 0
var wins: int = 0
var matches_played: int = 0
var match_history: Array = []

var suit_color: Color = Color(0.11, 0.16, 0.28, 1.0)
var visor_color: Color = Color(0.0, 0.9, 1.0, 1.0)
var accessory_id: int = 0

var master_volume: float = 0.8
var camera_sensitivity: float = 0.003


func _ready() -> void:
	load_data()
	apply_audio_settings()


func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "player_name", player_name)
	config.set_value("profile", "total_score", total_score)
	config.set_value("profile", "wins", wins)
	config.set_value("profile", "matches_played", matches_played)
	config.set_value("profile", "match_history", match_history)
	config.set_value("customization", "suit_color", suit_color)
	config.set_value("customization", "visor_color", visor_color)
	config.set_value("customization", "accessory_id", accessory_id)
	config.set_value("settings", "master_volume", master_volume)
	config.set_value("settings", "camera_sensitivity", camera_sensitivity)
	config.save(SAVE_PATH)


func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	player_name = str(config.get_value("profile", "player_name", "Agente"))
	total_score = int(config.get_value("profile", "total_score", 0))
	wins = int(config.get_value("profile", "wins", 0))
	matches_played = int(config.get_value("profile", "matches_played", 0))
	match_history = config.get_value("profile", "match_history", [])
	suit_color = config.get_value("customization", "suit_color", Color(0.11, 0.16, 0.28, 1.0))
	visor_color = config.get_value("customization", "visor_color", Color(0.0, 0.9, 1.0, 1.0))
	accessory_id = int(config.get_value("customization", "accessory_id", 0))
	master_volume = float(config.get_value("settings", "master_volume", 0.8))
	camera_sensitivity = float(config.get_value("settings", "camera_sensitivity", 0.003))


func record_match(mode_name: String, won: bool, points: int) -> void:
	var entry := {
		"mode": mode_name,
		"won": won,
		"points": points,
	}
	match_history.push_front(entry)
	if match_history.size() > 10:
		match_history.resize(10)
	save_data()


func apply_audio_settings() -> void:
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(clampf(master_volume, 0.001, 1.0)))
		AudioServer.set_bus_mute(bus_idx, master_volume <= 0.01)
