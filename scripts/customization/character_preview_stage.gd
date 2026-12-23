extends Node3D
## Escenario 3D interactivo para vista previa del personaje en Personalización.
## Incluye mini isla flotante animada (nubes, cristales, mariposas), giro 360°, zoom y animaciones.

const MIN_CAM_Z := 2.2
const MAX_CAM_Z := 5.4

const CHARACTER_SCENES := {
	"human_male": "res://assets/characters/humans/human_male.glb",
	"human_female": "res://assets/characters/humans/human_female.glb",
	"fox_male": "res://assets/characters/animals/fox_adventurer.glb",
	"fox_female": "res://assets/characters/animals/fox_adventurer.glb",
	"wolf_male": "res://assets/characters/animals/wolf_explorer.glb",
	"wolf_female": "res://assets/characters/animals/wolf_explorer.glb",
	"cat_male": "res://assets/characters/animals/cat_traveler.glb",
	"cat_female": "res://assets/characters/animals/cat_traveler.glb",
	"rabbit_male": "res://assets/characters/animals/rabbit_adventurer.glb",
	"rabbit_female": "res://assets/characters/animals/rabbit_adventurer.glb",
}

@onready var character_pivot: Node3D = $CharacterPivot
@onready var adventurer_model: Node3D = $CharacterPivot/AdventurerModel
@onready var camera: Camera3D = $Camera3D
@onready var crystals_root: Node3D = get_node_or_null("IslandRoot/Crystals")
@onready var clouds_root: Node3D = $CloudsRoot
@onready var butterflies_root: Node3D = $ButterfliesRoot
@onready var bg_world: Node3D = $BackgroundWorld

var _anim_player: AnimationPlayer = null
var _target_cam_z: float = 4.15
var _current_model_key: String = ""
var _env_time: float = 0.0
var _butterflies: Array[Dictionary] = []


func _ready() -> void:
	_setup_anim_player()
	_spawn_butterflies()


func _spawn_butterflies() -> void:
	var colors := [
		Color(1.0, 0.78, 0.18, 1.0),
		Color(1.0, 0.44, 0.56, 1.0),
		Color(0.24, 0.88, 0.94, 1.0),
	]
	for i in colors.size():
		var pivot := Node3D.new()
		var wing_mat := StandardMaterial3D.new()
		wing_mat.albedo_color = colors[i]
		wing_mat.emission_enabled = true
		wing_mat.emission = colors[i] * 0.35
		wing_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

		var wing_mesh := BoxMesh.new()
		wing_mesh.size = Vector3(0.06, 0.006, 0.045)
		wing_mesh.material = wing_mat

		var wing_l := MeshInstance3D.new()
		wing_l.mesh = wing_mesh
		wing_l.position = Vector3(-0.032, 0, 0)
		pivot.add_child(wing_l)

		var wing_r := MeshInstance3D.new()
		wing_r.mesh = wing_mesh
		wing_r.position = Vector3(0.032, 0, 0)
		pivot.add_child(wing_r)

		butterflies_root.add_child(pivot)
		_butterflies.append({
			"node": pivot,
			"wing_l": wing_l,
			"wing_r": wing_r,
			"radius": 1.15 + float(i) * 0.25,
			"speed": 0.75 + float(i) * 0.22,
			"phase": float(i) * 2.1,
			"height": 0.55 + float(i) * 0.28,
		})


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
	_env_time += delta

	# Cristales flotando suavemente
	if crystals_root:
		var idx := 0
		for c in crystals_root.get_children():
			if c is Node3D:
				c.position.y = 0.22 + sin(_env_time * 1.8 + float(idx) * 1.4) * 0.045
				c.rotate_y(delta * (0.45 if idx % 2 == 0 else -0.38))
			idx += 1

	# Nubes flotando con suavidad en el cielo
	if clouds_root:
		var c_idx := 0
		for cloud in clouds_root.get_children():
			if cloud is Node3D:
				cloud.position.y += sin(_env_time * 0.7 + float(c_idx) * 2.0) * 0.0008
				cloud.position.x += sin(_env_time * 0.25 + float(c_idx) * 1.5) * 0.0012
			c_idx += 1

	# Islas lejanas flotando suavemente
	if bg_world:
		var f_idx := 0
		for node in bg_world.get_children():
			if node is Node3D and node.name.begins_with("FarIsland"):
				node.position.y += sin(_env_time * 0.55 + float(f_idx) * 1.9) * 0.0012
				f_idx += 1

	# Mariposas volando alrededor de las flores y arbolitos
	for b in _butterflies:
		var node: Node3D = b["node"]
		var ang: float = _env_time * float(b["speed"]) + float(b["phase"])
		var r: float = float(b["radius"])
		node.position = Vector3(
			cos(ang) * r,
			float(b["height"]) + sin(_env_time * 2.6 + float(b["phase"])) * 0.14,
			sin(ang) * r * 0.72 - 0.15
		)
		node.rotation.y = -ang
		var flap: float = sin(_env_time * 14.0 + float(b["phase"])) * 0.65
		(b["wing_l"] as Node3D).rotation.z = flap
		(b["wing_r"] as Node3D).rotation.z = -flap


func rotate_character(delta_radians: float) -> void:
	character_pivot.rotate_y(delta_radians)


func adjust_zoom(delta_z: float) -> void:
	_target_cam_z = clampf(_target_cam_z + delta_z, MIN_CAM_Z, MAX_CAM_Z)


func reset_camera() -> void:
	character_pivot.rotation.y = 0.0
	_target_cam_z = 4.15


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
