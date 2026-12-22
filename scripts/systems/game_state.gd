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
var level: int = 1
var xp: int = 0
var coins: int = 150
var total_score: int = 0
var wins: int = 0
var matches_played: int = 0
var match_history: Array = []

var suit_color: Color = Color(0.22, 0.56, 0.34, 1.0)
var visor_color: Color = Color(0.95, 0.78, 0.28, 1.0)
var accessory_id: int = 0
var backpack_enabled: bool = true

var master_volume: float = 0.8
var camera_sensitivity: float = 0.003


func _ready() -> void:
	load_data()
	apply_audio_settings()


func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "player_name", player_name)
	config.set_value("profile", "level", level)
	config.set_value("profile", "xp", xp)
	config.set_value("profile", "coins", coins)
	config.set_value("profile", "total_score", total_score)
	config.set_value("profile", "wins", wins)
	config.set_value("profile", "matches_played", matches_played)
	config.set_value("profile", "match_history", match_history)
	config.set_value("customization", "suit_color", suit_color)
	config.set_value("customization", "visor_color", visor_color)
	config.set_value("customization", "accessory_id", accessory_id)
	config.set_value("customization", "backpack_enabled", backpack_enabled)
	config.set_value("settings", "master_volume", master_volume)
	config.set_value("settings", "camera_sensitivity", camera_sensitivity)
	config.save(SAVE_PATH)


func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	player_name = str(config.get_value("profile", "player_name", "Agente"))
	level = int(config.get_value("profile", "level", 1))
	xp = int(config.get_value("profile", "xp", 0))
	coins = int(config.get_value("profile", "coins", 150))
	total_score = int(config.get_value("profile", "total_score", 0))
	wins = int(config.get_value("profile", "wins", 0))
	matches_played = int(config.get_value("profile", "matches_played", 0))
	match_history = config.get_value("profile", "match_history", [])
	suit_color = config.get_value("customization", "suit_color", Color(0.22, 0.56, 0.34, 1.0))
	visor_color = config.get_value("customization", "visor_color", Color(0.95, 0.78, 0.28, 1.0))
	accessory_id = int(config.get_value("customization", "accessory_id", 0))
	backpack_enabled = bool(config.get_value("customization", "backpack_enabled", true))
	master_volume = float(config.get_value("settings", "master_volume", 0.8))
	camera_sensitivity = float(config.get_value("settings", "camera_sensitivity", 0.003))


func add_rewards(xp_amount: int, coins_amount: int) -> void:
	xp += maxi(xp_amount, 0)
	coins += maxi(coins_amount, 0)
	level = 1 + (xp / 250)
	save_data()


func get_achievements() -> Array[String]:
	var unlocked: Array[String] = []
	if matches_played >= 1:
		unlocked.append("Primer Viaje (1 partida)")
	if wins >= 3:
		unlocked.append("Héroe de Equipo (3 victorias)")
	if coins >= 200:
		unlocked.append("Coleccionista Dorado (200+ monedas)")
	if level >= 2:
		unlocked.append("Aventurero Experto (Nivel 2+)")
	return unlocked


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
