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
var autumn_race_best_time: float = 0.0

var species_id: String = "human"
var body_type: String = "male"
var body_build: int = 0
var suit_color: Color = Color(0.22, 0.56, 0.34, 1.0)
var top_style: int = 0
var pants_color: Color = Color(0.2, 0.28, 0.42, 1.0)
var pants_style: int = 0
var boots_color: Color = Color(0.38, 0.24, 0.14, 1.0)
var boots_style: int = 0
var skin_color: Color = Color(0.94, 0.78, 0.65, 1.0)
var hair_style: int = 0
var hair_color: Color = Color(0.26, 0.16, 0.1, 1.0)
var face_expression: int = 0
var glasses_enabled: bool = false
var visor_color: Color = Color(0.95, 0.78, 0.28, 1.0)
var accessory_id: int = 0
var face_acc_id: int = 0
var neck_id: int = 0
var hands_id: int = 0
var waist_id: int = 0
var back_extra_id: int = 0
var pet_id: int = 0
var scarf_enabled: bool = false
var gloves_enabled: bool = false
var backpack_enabled: bool = true
var backpack_style: int = 1
var backpack_color: Color = Color(0.56, 0.36, 0.2, 1.0)
var profession_id: String = "AVENTURERO"
var profession_xp: Dictionary = {}
var unlocked_items: Array = []

var master_volume: float = 0.8
var music_volume: float = 0.7
var sfx_volume: float = 0.85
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
	config.set_value("customization", "species_id", species_id)
	config.set_value("customization", "body_type", body_type)
	config.set_value("customization", "body_build", body_build)
	config.set_value("customization", "suit_color", suit_color)
	config.set_value("customization", "top_style", top_style)
	config.set_value("customization", "pants_color", pants_color)
	config.set_value("customization", "pants_style", pants_style)
	config.set_value("customization", "boots_color", boots_color)
	config.set_value("customization", "boots_style", boots_style)
	config.set_value("customization", "skin_color", skin_color)
	config.set_value("customization", "hair_style", hair_style)
	config.set_value("customization", "hair_color", hair_color)
	config.set_value("customization", "face_expression", face_expression)
	config.set_value("customization", "glasses_enabled", glasses_enabled)
	config.set_value("customization", "visor_color", visor_color)
	config.set_value("customization", "accessory_id", accessory_id)
	config.set_value("customization", "face_acc_id", face_acc_id)
	config.set_value("customization", "neck_id", neck_id)
	config.set_value("customization", "hands_id", hands_id)
	config.set_value("customization", "waist_id", waist_id)
	config.set_value("customization", "back_extra_id", back_extra_id)
	config.set_value("customization", "pet_id", pet_id)
	config.set_value("customization", "scarf_enabled", scarf_enabled)
	config.set_value("customization", "gloves_enabled", gloves_enabled)
	config.set_value("customization", "backpack_enabled", backpack_enabled)
	config.set_value("customization", "backpack_style", backpack_style)
	config.set_value("customization", "backpack_color", backpack_color)
	config.set_value("customization", "profession_id", profession_id)
	config.set_value("customization", "profession_xp", profession_xp)
	config.set_value("customization", "unlocked_items", unlocked_items)
	config.set_value("settings", "master_volume", master_volume)
	config.set_value("settings", "music_volume", music_volume)
	config.set_value("settings", "sfx_volume", sfx_volume)
	config.set_value("settings", "camera_sensitivity", camera_sensitivity)
	config.set_value("records", "autumn_race_best_time", autumn_race_best_time)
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
	species_id = str(config.get_value("customization", "species_id", "human"))
	body_type = str(config.get_value("customization", "body_type", "male"))
	body_build = int(config.get_value("customization", "body_build", 0))
	suit_color = config.get_value("customization", "suit_color", Color(0.22, 0.56, 0.34, 1.0))
	top_style = int(config.get_value("customization", "top_style", 0))
	pants_color = config.get_value("customization", "pants_color", Color(0.2, 0.28, 0.42, 1.0))
	pants_style = int(config.get_value("customization", "pants_style", 0))
	boots_color = config.get_value("customization", "boots_color", Color(0.38, 0.24, 0.14, 1.0))
	boots_style = int(config.get_value("customization", "boots_style", 0))
	skin_color = config.get_value("customization", "skin_color", Color(0.94, 0.78, 0.65, 1.0))
	hair_style = int(config.get_value("customization", "hair_style", 0))
	hair_color = config.get_value("customization", "hair_color", Color(0.26, 0.16, 0.1, 1.0))
	face_expression = int(config.get_value("customization", "face_expression", 0))
	glasses_enabled = bool(config.get_value("customization", "glasses_enabled", false))
	visor_color = config.get_value("customization", "visor_color", Color(0.95, 0.78, 0.28, 1.0))
	accessory_id = int(config.get_value("customization", "accessory_id", 0))
	face_acc_id = int(config.get_value("customization", "face_acc_id", 1 if bool(config.get_value("customization", "glasses_enabled", false)) else 0))
	neck_id = int(config.get_value("customization", "neck_id", 1 if bool(config.get_value("customization", "scarf_enabled", false)) else 0))
	hands_id = int(config.get_value("customization", "hands_id", 1 if bool(config.get_value("customization", "gloves_enabled", false)) else 0))
	waist_id = int(config.get_value("customization", "waist_id", 0))
	back_extra_id = int(config.get_value("customization", "back_extra_id", 0))
	pet_id = int(config.get_value("customization", "pet_id", 0))
	scarf_enabled = bool(config.get_value("customization", "scarf_enabled", false))
	gloves_enabled = bool(config.get_value("customization", "gloves_enabled", false))
	backpack_enabled = bool(config.get_value("customization", "backpack_enabled", true))
	backpack_style = int(config.get_value("customization", "backpack_style", 1))
	backpack_color = config.get_value("customization", "backpack_color", Color(0.56, 0.36, 0.2, 1.0))
	profession_id = str(config.get_value("customization", "profession_id", "AVENTURERO"))
	profession_xp = config.get_value("customization", "profession_xp", {})
	unlocked_items = config.get_value("customization", "unlocked_items", [])
	master_volume = float(config.get_value("settings", "master_volume", 0.8))
	music_volume = float(config.get_value("settings", "music_volume", 0.7))
	sfx_volume = float(config.get_value("settings", "sfx_volume", 0.85))
	camera_sensitivity = float(config.get_value("settings", "camera_sensitivity", 0.003))
	autumn_race_best_time = float(config.get_value("records", "autumn_race_best_time", 0.0))


func add_rewards(xp_amount: int, coins_amount: int) -> void:
	xp += maxi(xp_amount, 0)
	coins += maxi(coins_amount, 0)
	level = 1 + (xp / 250)
	var cur_pxp: int = int(profession_xp.get(profession_id, 0))
	profession_xp[profession_id] = cur_pxp + maxi(xp_amount, 0)
	save_data()


func get_profession_level(prof_id: String) -> int:
	return 1 + (int(profession_xp.get(prof_id, 0)) / 150)


func is_item_unlocked(item_id: String) -> bool:
	return unlocked_items.has(item_id)


func buy_item(item_id: String, price: int) -> bool:
	if is_item_unlocked(item_id) or coins < price:
		return false
	coins -= price
	unlocked_items.append(item_id)
	save_data()
	return true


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
