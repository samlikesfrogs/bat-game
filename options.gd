extends CanvasLayer


signal closed
signal settings_loaded

const SETTINGS_PATH := "user://settings.cfg"

@onready var volume: HSlider = $Control/PanelContainer/MarginContainer/VBoxContainer/TextureProgressBar/HSlider
@onready var fullscreen: CheckButton = $Control/PanelContainer/MarginContainer/VBoxContainer/CheckButton
@onready var back: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/Button

func _ready() -> void:
	volume.value_changed.connect(on_volume_changed)
	fullscreen.toggled.connect(on_fullscreen_toggled)
	back.pressed.connect(on_back_pressed)
	$Control/PanelContainer.reset_size()
	load_settings()
	
func on_volume_changed(value:float):
	var bus_idx := AudioServer.get_bus_index("Master")
	if value <= 0.001:
		AudioServer.set_bus_mute(bus_idx, true)
	else:
		AudioServer.set_bus_mute(bus_idx, false)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))
	save_settings()
	
func on_fullscreen_toggled(enabled:bool):
	var mode := DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	save_settings()
	
func on_back_pressed():
	hide()
	closed.emit()
	
func save_settings():
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", volume.value)
	cfg.set_value("video", "fullscreen", fullscreen.button_pressed)
	cfg.save(SETTINGS_PATH)
	
func load_settings():
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	var vol: float = cfg.get_value("audio", "master_volume", volume.value) if err == OK else 0.8
	var is_fullscreen:bool = cfg.get_value("video", "fullscreen", fullscreen.button_pressed) if err == OK else true
	
	volume.set_value_no_signal(vol) 
	fullscreen.set_pressed_no_signal(is_fullscreen) 
	apply_wo_saving(vol, is_fullscreen) 
	settings_loaded.emit()
	
func apply_wo_saving(vol:float, is_fullscreen:bool):
	var bus_idx := AudioServer.get_bus_index("Master")
	if vol <= 0.001:
		AudioServer.set_bus_mute(bus_idx, true)
	else:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))
	var target = DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target:
		print("Current mode: ", DisplayServer.window_get_mode(), " | Target: ", target, " | is_fullscreen: ", is_fullscreen)
		DisplayServer.window_set_mode(target)
	
