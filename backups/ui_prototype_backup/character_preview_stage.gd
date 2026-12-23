extends Node3D
## Escenario 3D interactivo para vista previa del personaje en Personalización.
## Permite giro 360°, zoom y reproducción de animaciones en vivo.

const MIN_CAM_Z := 2.1
const MAX_CAM_Z := 5.2

const CHARACTER_SCENES := {
	"human_male": "res://assets/characters/humans/human_male.glb",
	"human_female": "res://assets/characters/humans/human_female.glb",
	"fox_male": "res://assets/characters/animals/fox_adventurer.glb",
	"fox_female": "res://assets/characters/animals/fox_adventurer.glb",
}

@onready var character_pivot: Node3D = $CharacterPivot
@onready var adventurer_model: Node3D = $CharacterPivot/AdventurerModel
@onready var camera: Camera3D = $Camera3D

var _anim_player: AnimationPlayer = null
var _target_cam_z: float = 3.4
var _current_model_key: String = ""


func _ready() -> void:
	_setup_anim_player()


func _setup_anim_player() -> void:
	_anim_player = adventurer_model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim_player:
		for anim_name in ["idle", "walk", "run", "jump", "fall", "celebrate"]:
			if _anim_player.has_animation(anim_name):
				var loop: bool = anim_name in ["idle", "walk", "run", "celebrate"]
				_anim_player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	play_animation("idle")


func _process(delta: float) -> void:
	camera.position.z = lerpf(camera.position.z, _target_cam_z, 10.0 * delta)


func rotate_character(delta_radians: float) -> void:
	character_pivot.rotate_y(delta_radians)


func adjust_zoom(delta_z: float) -> void:
	_target_cam_z = clampf(_target_cam_z + delta_z, MIN_CAM_Z, MAX_CAM_Z)


func reset_camera() -> void:
	character_pivot.rotation.y = 0.0
	_target_cam_z = 3.4


func play_animation(anim_name: String) -> void:
	if _anim_player and _anim_player.has_animation(anim_name):
		_anim_player.play(anim_name, 0.15)


func apply_preview_data(data: Dictionary) -> void:
	var sp: String = str(data.get("species_id", GameState.species_id))
	var bt: String = str(data.get("body_type", GameState.body_type))
	var key := "%s_%s" % [sp, bt]
	if key != _current_model_key and CHARACTER_SCENES.has(key) and ResourceLoader.exists(CHARACTER_SCENES[key]):
		_swap_model(CHARACTER_SCENES[key], key)
	CharacterAppearance.apply_to_model(adventurer_model, data)


func _swap_model(scene_path: String, key: String) -> void:
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return
	var new_model := packed.instantiate() as Node3D
	if new_model == null:
		return
	new_model.name = "AdventurerModel"
	if adventurer_model:
		character_pivot.remove_child(adventurer_model)
		adventurer_model.queue_free()
	character_pivot.add_child(new_model)
	adventurer_model = new_model
	_current_model_key = key
	_setup_anim_player()
