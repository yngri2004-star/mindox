extends Control
## Pantalla de Inicio de Sesión y Registro solo con Usuario y Contraseña.
## El servidor se gestiona internamente sin mostrar el enlace en la UI.

@onready var password_input: LineEdit = $CenterContainer/Panel/Layout/PasswordInput
@onready var username_input: LineEdit = $CenterContainer/Panel/Layout/UsernameInput
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel
@onready var login_button: Button = $CenterContainer/Panel/Layout/ButtonsRow/LoginButton
@onready var register_button: Button = $CenterContainer/Panel/Layout/ButtonsRow/RegisterButton

var _request_pending: bool = false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	status_label.text = ""
	NakamaManager.auth_succeeded.connect(_on_auth_succeeded)
	NakamaManager.auth_failed.connect(_on_auth_failed)
	password_input.text_submitted.connect(func(_t: String) -> void:
		_submit(false)
	)


func _set_busy(busy: bool) -> void:
	_request_pending = busy
	login_button.disabled = busy
	register_button.disabled = busy


func _is_valid_username(user: String) -> bool:
	if user.length() < 3 or user.length() > 24:
		return false
	var regex := RegEx.new()
	regex.compile("^[A-Za-z0-9_.-]+$")
	return regex.search(user) != null


func _submit(create_account: bool) -> void:
	if _request_pending:
		return
	var username: String = username_input.text.strip_edges()
	var password: String = password_input.text

	if not _is_valid_username(username):
		status_label.text = "Usa un usuario de 3 a 24 caracteres (letras, números, _ . -)."
		return
	if password.length() < 8:
		status_label.text = "La contraseña debe tener al menos 8 caracteres."
		return

	status_label.text = "Creando cuenta..." if create_account else "Iniciando sesión..."
	_set_busy(true)

	# Si el servidor gratuito estaba dormido, avisa amablemente tras 3 segundos.
	get_tree().create_timer(3.0).timeout.connect(func() -> void:
		if is_instance_valid(self) and _request_pending and is_inside_tree():
			status_label.text = "Despertando servidor, espera un momento..."
	)

	await NakamaManager.authenticate_username(username, password, create_account)


func _on_login_button_pressed() -> void:
	await _submit(false)


func _on_register_button_pressed() -> void:
	await _submit(true)


func _on_auth_succeeded() -> void:
	_set_busy(false)
	get_tree().change_scene_to_file("res://scenes/lobby/lobby_menu.tscn")


func _on_auth_failed(reason: String) -> void:
	_set_busy(false)
	status_label.text = reason


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
