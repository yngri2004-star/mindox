extends Control
## Pantalla de Configuración (volumen y sensibilidad de cámara).

@onready var volume_slider: HSlider = $CenterContainer/Panel/Layout/VolumeRow/VolumeSlider
@onready var volume_value_label: Label = $CenterContainer/Panel/Layout/VolumeRow/VolumeValue
@onready var sens_slider: HSlider = $CenterContainer/Panel/Layout/SensRow/SensSlider
@onready var sens_value_label: Label = $CenterContainer/Panel/Layout/SensRow/SensValue


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	volume_slider.value = GameState.master_volume * 100.0
	sens_slider.value = GameState.camera_sensitivity * 1000.0
	_update_labels()


func _on_volume_slider_value_changed(value: float) -> void:
	GameState.master_volume = value / 100.0
	GameState.apply_audio_settings()
	AudioManager.apply_volumes()
	_update_labels()


func _on_sens_slider_value_changed(value: float) -> void:
	GameState.camera_sensitivity = value / 1000.0
	_update_labels()


func _update_labels() -> void:
	volume_value_label.text = "%d%%" % int(round(volume_slider.value))
	sens_value_label.text = "%.1f" % sens_slider.value


func _on_back_button_pressed() -> void:
	GameState.save_data()
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
