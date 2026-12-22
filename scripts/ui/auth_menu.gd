extends Control
## Pantalla de Inicio de Sesión y Registro real mediante Nakama.

@onready var host_input: LineEdit = $CenterContainer/Panel/Layout/HostRow/HostInput
@onready var email_input: LineEdit = $CenterContainer/Panel/Layout/EmailInput
@onready var password_input: LineEdit = $CenterContainer/Panel/Layout/PasswordInput
@onready var username_input: LineEdit = $CenterContainer/Panel/Layout/UsernameInput
@onready var status_label: Label = $CenterContainer/Panel/Layout/StatusLabel
@onready var login_button: Button = $CenterContainer/Panel/Layout/ButtonsRow/LoginButton
@onready var register_button: Button = $CenterContainer/Panel/Layout/ButtonsRow/RegisterButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	host_input.text = NakamaManager.server_host
	status_label.text = ""
	NakamaManager.auth_succeeded.connect(_on_auth_succeeded)
	NakamaManager.auth_failed.connect(_on_auth_failed)


func _set_busy(busy: bool) -> void:
	login_button.disabled = busy
	register_button.disabled = busy


func _submit(create_account: bool) -> void:
	var host: String = host_input.text.strip_edges()
	var email: String = email_input.text.strip_edges()
	var password: String = password_input.text
	var username: String = username_input.text.strip_edges()

	if host.is_empty() or email.is_empty() or password.length() < 8:
		status_label.text = "Ingresa servidor, correo y contraseña (mín. 8 caracteres)."
		return

	NakamaManager.server_host = host
	status_label.text = "Conectando con Nakama..."
	_set_busy(true)
	await NakamaManager.authenticate_email(email, password, username, create_account)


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
