extends Node
## Gestor global de música y efectos de sonido de MINDOX.

const SFX_PATHS := {
	"click": "res://assets/audio/sfx_click.wav",
	"jump": "res://assets/audio/sfx_jump.wav",
	"collect": "res://assets/audio/sfx_collect.wav",
	"victory": "res://assets/audio/sfx_victory.wav",
	"alert": "res://assets/audio/sfx_alert.wav",
}

const BGM_PATH := "res://assets/audio/bgm_adventure.wav"

var _bgm_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _sfx_cache: Dictionary = {}


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	add_child(_bgm_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SFXPlayer"
	add_child(_sfx_player)

	for key in SFX_PATHS:
		var stream := load(SFX_PATHS[key]) as AudioStream
		if stream:
			_sfx_cache[key] = stream

	apply_volumes()
	start_adventure_music()

	# Conecta automáticamente cualquier botón nuevo que aparezca en el árbol.
	get_tree().node_added.connect(_on_node_added)
	_hook_buttons_recursive(get_tree().root)


func start_adventure_music() -> void:
	var bgm := load(BGM_PATH) as AudioStreamWAV
	if bgm:
		bgm.loop_mode = AudioStreamWAV.LOOP_FORWARD
		bgm.loop_end = int(bgm.get_length() * bgm.mix_rate)
		_bgm_player.stream = bgm
		_bgm_player.play()


func apply_volumes() -> void:
	var master_scale: float = clampf(GameState.master_volume, 0.0, 1.0)
	var music_lin: float = clampf(GameState.music_volume * master_scale, 0.0001, 1.0)
	var sfx_lin: float = clampf(GameState.sfx_volume * master_scale, 0.0001, 1.0)

	if is_instance_valid(_bgm_player):
		_bgm_player.volume_db = -80.0 if music_lin <= 0.005 else linear_to_db(music_lin)
	if is_instance_valid(_sfx_player):
		_sfx_player.volume_db = -80.0 if sfx_lin <= 0.005 else linear_to_db(sfx_lin)


func play_sfx(sfx_name: String) -> void:
	if not _sfx_cache.has(sfx_name):
		return
	_sfx_player.stream = _sfx_cache[sfx_name]
	_sfx_player.play()


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		var btn := node as BaseButton
		if not btn.pressed.is_connected(_on_any_button_pressed):
			btn.pressed.connect(_on_any_button_pressed)


func _hook_buttons_recursive(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_hook_buttons_recursive(child)


func _on_any_button_pressed() -> void:
	play_sfx("click")


func _exit_tree() -> void:
	if get_tree() and get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	if is_instance_valid(_bgm_player):
		_bgm_player.stop()
		_bgm_player.stream = null
	if is_instance_valid(_sfx_player):
		_sfx_player.stop()
		_sfx_player.stream = null
	_sfx_cache.clear()
