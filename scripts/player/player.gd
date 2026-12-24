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
@export var auto_follow_camera: bool = true
@export var camera_follow_speed: float = 2.6
@export var camera_manual_delay: float = 1.4

@onready var visuals: Node3D = $Visuals
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var external_move_input: Vector2 = Vector2.ZERO
var current_state: StringName = &"idle"
var can_move: bool = true
var _speed_multiplier: float = 1.0
var _boost_time_left: float = 0.0
var _knockback_vel: Vector3 = Vector3.ZERO
var _knockback_time: float = 0.0
var _nearby_interactable: Node = null
var _anim_player: AnimationPlayer = null
var _celebrating: bool = false
var _time_since_manual_cam: float = 0.0
var _jumped: bool = false
var _was_on_floor: bool = true
var _fall_time: float = 0.0
var _void_falling: bool = false


func _ready() -> void:
	add_to_group("player")
	# Evita que el SpringArm3D choque contra el propio cuerpo del jugador.
	spring_arm.add_excluded_object(get_rid())
	mouse_sensitivity = GameState.camera_sensitivity
	_anim_player = visuals.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_configure_looping_animations()
	_apply_customization()
	_play_anim(&"idle")


func _configure_looping_animations() -> void:
	if _anim_player == null:
		return
	for anim_name in ["idle", "walk", "run", "fall", "celebrate"]:
		if _anim_player.has_animation(anim_name):
			_anim_player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
	if _anim_player.has_animation("jump"):
		_anim_player.get_animation("jump").loop_mode = Animation.LOOP_NONE


func _apply_customization() -> void:
	var model := visuals.get_node_or_null("AdventurerModel")
	if model:
		CharacterAppearance.apply_to_model(model, {})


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

	if _knockback_time > 0.0:
		_knockback_time -= delta
		velocity.x = _knockback_vel.x
		velocity.z = _knockback_vel.z
		_knockback_vel.x = move_toward(_knockback_vel.x, 0.0, 26.0 * delta)
		_knockback_vel.z = move_toward(_knockback_vel.z, 0.0, 26.0 * delta)
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		_update_movement_state()
		return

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
		_jumped = true
		AudioManager.play_sfx("jump")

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

	# Seguir suavemente la espalda del personaje si no se está girando manualmente la cámara.
	_time_since_manual_cam += delta
	if auto_follow_camera and move_direction != Vector3.ZERO and _time_since_manual_cam >= camera_manual_delay:
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, visuals.rotation.y, camera_follow_speed * delta)

	move_and_slide()
	_update_movement_state()


func _update_fall_and_landing_feel(delta: float) -> void:
	var on_floor := is_on_floor()
	if not on_floor:
		if velocity.y < -0.5:
			_fall_time += delta
			var fall_ratio := clampf(-velocity.y / 14.0, 0.0, 1.0)
			visuals.rotation.x = lerpf(visuals.rotation.x, 0.14 + fall_ratio * 0.16, 8.0 * delta)
			visuals.rotation.z = lerpf(visuals.rotation.z, sin(_fall_time * 9.5) * (0.06 + fall_ratio * 0.05), 10.0 * delta)
			var target_sc := Vector3(1.0 - fall_ratio * 0.06, 1.0 + fall_ratio * 0.08, 1.0 - fall_ratio * 0.06)
			visuals.scale = visuals.scale.lerp(target_sc, 8.0 * delta)
		else:
			_fall_time = 0.0
			visuals.rotation.x = lerpf(visuals.rotation.x, -0.08, 8.0 * delta)
			visuals.rotation.z = lerpf(visuals.rotation.z, 0.0, 10.0 * delta)
			visuals.scale = visuals.scale.lerp(Vector3(0.95, 1.06, 0.95), 8.0 * delta)
	else:
		if not _was_on_floor:
			# Pequeño squash al aterrizar
			visuals.scale = Vector3(1.13, 0.85, 1.13)
		_fall_time = 0.0
		visuals.rotation.x = lerpf(visuals.rotation.x, 0.0, 12.0 * delta)
		visuals.rotation.z = lerpf(visuals.rotation.z, 0.0, 12.0 * delta)
		visuals.scale = visuals.scale.lerp(Vector3.ONE, 12.0 * delta)
	_was_on_floor = on_floor


func _rotate_camera(delta_angles: Vector2) -> void:
	_time_since_manual_cam = 0.0
	camera_pivot.rotate_y(-delta_angles.x)
	var next_pitch: float = camera_pivot.rotation.x - delta_angles.y
	camera_pivot.rotation.x = clamp(next_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))


func _update_movement_state() -> void:
	if _celebrating:
		return
	if is_on_floor():
		_jumped = false
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	var next_state: StringName = &"idle"
	if not is_on_floor():
		# Si saltaste desde el suelo, mantén la pose de salto casi todo el salto normal.
		# Si te caes del borde (caminando o bajando más allá del suelo), cambia a caída.
		var fall_threshold: float = -5.2 if _jumped else -1.5
		next_state = &"fall" if velocity.y < fall_threshold else &"jump"
	elif horiz_speed > 6.6:
		next_state = &"run"
	elif horiz_speed > 0.15:
		next_state = &"walk"

	if next_state != current_state:
		current_state = next_state
		_play_anim(current_state)


func _play_anim(anim_name: StringName) -> void:
	if _anim_player == null:
		return
	var target := str(anim_name)
	if _anim_player.has_animation(target) and _anim_player.current_animation != target:
		_anim_player.play(target, 0.15)


func play_celebrate() -> void:
	_celebrating = true
	_play_anim(&"celebrate")


## Animación dramática cuando el jugador cae al vacío en un minijuego.
func play_void_fall_anim() -> void:
	if _void_falling:
		return
	_void_falling = true
	can_move = false
	_play_anim(&"fall")

	# Pequeña nube/chispas celestes al caer (ligero para Android)
	var p := CPUParticles3D.new()
	p.amount = 18
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 0.85
	var sm := SphereMesh.new()
	sm.radius = 0.10
	sm.height = 0.20
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.88, 1.0, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.28, 0.84, 1.0, 1.0)
	mat.emission_energy_multiplier = 1.6
	sm.material = mat
	p.mesh = sm
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 4.5
	p.position = Vector3(0.0, 0.9, 0.0)
	add_child(p)
	p.emitting = true

	var tw := create_tween().set_parallel(true)
	tw.tween_property(visuals, "rotation:y", visuals.rotation.y + TAU * 1.5, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(visuals, "rotation:x", 0.72, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(visuals, "scale", Vector3(0.18, 0.18, 0.18), 1.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Permite que el joystick virtual de Android envíe la dirección de movimiento.
func set_move_input(direction: Vector2) -> void:
	external_move_input = direction.limit_length(1.0)


## Permite que un botón táctil dispare el salto.
func request_jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity
		_jumped = true
		AudioManager.play_sfx("jump")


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


## Aplica un empuje/rebote lateral real (usado por péndulos/tambores giratorios).
func apply_knockback(impulse: Vector3, duration: float = 0.28) -> void:
	_knockback_vel = Vector3(impulse.x, 0.0, impulse.z)
	_knockback_time = duration
	velocity.x = impulse.x
	velocity.z = impulse.z
	if impulse.y != 0.0:
		velocity.y = impulse.y
