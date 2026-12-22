extends CharacterBody3D
## Controlador principal del personaje en tercera persona para MINDOX.
## Soporta teclado/ratón en Windows y está preparado para joystick/táctil en Android.

@export_group("Movimiento")
@export var move_speed: float = 6.0
@export var jump_velocity: float = 5.5
@export var rotation_speed: float = 12.0

@export_group("Cámara")
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.005
@export var min_pitch_deg: float = -45.0
@export var max_pitch_deg: float = 35.0

@onready var visuals: Node3D = $Visuals
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var external_move_input: Vector2 = Vector2.ZERO
var current_state: StringName = &"idle"
var can_move: bool = true
var _speed_multiplier: float = 1.0
var _boost_time_left: float = 0.0
var _nearby_interactable: Node = null


func _ready() -> void:
	add_to_group("player")
	# Evita que el SpringArm3D choque contra el propio cuerpo del jugador.
	spring_arm.add_excluded_object(get_rid())
	mouse_sensitivity = GameState.camera_sensitivity
	_apply_customization()


func _apply_customization() -> void:
	var body_mesh := visuals.get_node_or_null("MeshInstance3D") as MeshInstance3D
	if body_mesh and body_mesh.mesh:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = GameState.suit_color
		mat.metallic = 0.4
		mat.roughness = 0.35
		body_mesh.material_override = mat

	var visor_mat := StandardMaterial3D.new()
	visor_mat.albedo_color = GameState.visor_color
	visor_mat.emission_enabled = true
	visor_mat.emission = GameState.visor_color
	visor_mat.emission_energy_multiplier = 2.0

	var visor_mesh := visuals.get_node_or_null("VisorMesh") as MeshInstance3D
	if visor_mesh:
		visor_mesh.material_override = visor_mat

	var antenna := visuals.get_node_or_null("AntennaAccessory") as MeshInstance3D
	var halo := visuals.get_node_or_null("HaloAccessory") as MeshInstance3D
	if antenna:
		antenna.visible = GameState.accessory_id == 1
		antenna.material_override = visor_mat
	if halo:
		halo.visible = GameState.accessory_id == 2
		halo.material_override = visor_mat

	var backpack := visuals.get_node_or_null("BackpackMesh") as MeshInstance3D
	if backpack:
		backpack.visible = GameState.backpack_enabled


func _unhandled_input(event: InputEvent) -> void:
	# En Windows: clic izquierdo captura el ratón; Escape lo libera.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Rotación de cámara con ratón (cuando está capturado) o con dedo en pantalla táctil.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative * mouse_sensitivity)
	elif event is InputEventScreenDrag:
		_rotate_camera(event.relative * touch_sensitivity)

	if event.is_action_pressed("interact"):
		trigger_interact()


func _physics_process(delta: float) -> void:
	if _boost_time_left > 0.0:
		_boost_time_left -= delta
		if _boost_time_left <= 0.0:
			_speed_multiplier = 1.0

	# 1. Aplicar gravedad cuando no está en el suelo.
	if not is_on_floor():
		velocity.y -= gravity * delta

	if not can_move:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	# 2. Salto con teclado (o botón táctil mediante request_jump()).
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# 3. Leer dirección de entrada (teclado o joystick virtual).
	var input_dir: Vector2 = external_move_input
	if input_dir == Vector2.ZERO:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")

	# 4. Convertir la dirección 2D en movimiento 3D relativo hacia donde mira la cámara.
	var cam_basis: Basis = camera_pivot.global_transform.basis
	var forward: Vector3 = cam_basis.z
	var right: Vector3 = cam_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var move_direction: Vector3 = (right * input_dir.x + forward * input_dir.y).normalized()
	var effective_speed: float = move_speed * _speed_multiplier

	if move_direction != Vector3.ZERO:
		velocity.x = move_direction.x * effective_speed
		velocity.z = move_direction.z * effective_speed

		# Rotar suavemente el modelo visual hacia la dirección del movimiento.
		var target_angle: float = atan2(-move_direction.x, -move_direction.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, effective_speed)
		velocity.z = move_toward(velocity.z, 0.0, effective_speed)

	move_and_slide()
	_update_movement_state()


func _rotate_camera(delta_angles: Vector2) -> void:
	camera_pivot.rotate_y(-delta_angles.x)
	var next_pitch: float = camera_pivot.rotation.x - delta_angles.y
	camera_pivot.rotation.x = clamp(next_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))


func _update_movement_state() -> void:
	if not is_on_floor():
		current_state = &"jump" if velocity.y > 0.0 else &"fall"
	elif Vector2(velocity.x, velocity.z).length() > 0.1:
		current_state = &"walk"
	else:
		current_state = &"idle"


## Permite que el joystick virtual de Android envíe la dirección de movimiento.
func set_move_input(direction: Vector2) -> void:
	external_move_input = direction.limit_length(1.0)


## Permite que un botón táctil dispare el salto.
func request_jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity


## Gancho para futuras interacciones con objetos, terminales o pistas.
func trigger_interact() -> void:
	if _nearby_interactable != null and _nearby_interactable.has_method("interact"):
		_nearby_interactable.interact()
		_nearby_interactable = null


func set_interactable(node: Node) -> void:
	_nearby_interactable = node


func clear_interactable(node: Node) -> void:
	if _nearby_interactable == node:
		_nearby_interactable = null


## Aplica un impulso temporal de velocidad (usado por zonas de turbo en minijuegos).
func apply_speed_boost(multiplier: float, duration: float) -> void:
	_speed_multiplier = maxf(multiplier, 1.0)
	_boost_time_left = maxf(duration, 0.1)
