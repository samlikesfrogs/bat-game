extends CanvasLayer


signal closed
signal settings_loaded

const SETTINGS_PATH := "user://settings.cfg"

@onready var master_volume: HSlider = $Control/PanelContainer/MarginContainer/GridContainer/TextureProgressBar/HSlider
@onready var sfx_volume: HSlider = $Control/PanelContainer/MarginContainer/GridContainer/TextureProgressBar2/HSlider
@onready var music_volume: HSlider = $Control/PanelContainer/MarginContainer/GridContainer/TextureProgressBar3/HSlider
@onready var fullscreen: CheckButton = $Control/PanelContainer/MarginContainer/GridContainer/CheckButton
@onready var back: Button = $Control/PanelContainer/MarginContainer/GridContainer/Button
@onready var back2: Button = $Control/PanelContainer2/MarginContainer/GridContainer/Button
@onready var controls: Button = $Control/PanelContainer/MarginContainer/GridContainer/Button2
@onready var panel1: PanelContainer = $Control/PanelContainer
@onready var panel2: PanelContainer = $Control/PanelContainer2

func _ready() -> void:
	master_volume.value_changed.connect(on_volume_changed.bind("Master", true))
	sfx_volume.value_changed.connect(on_volume_changed.bind("SFX", true))
	music_volume.value_changed.connect(on_volume_changed.bind("Music", true))
	fullscreen.toggled.connect(on_fullscreen_toggled)
	back.pressed.connect(on_back_pressed)
	back2.pressed.connect(on_back_pressed)
	controls.pressed.connect(on_controls_pressed)
	load_settings()
	on_off(panel1, true)
	
func on_volume_changed(value:float, bus_name, save:bool):
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if value <= 0.001:
		AudioServer.set_bus_mute(bus_idx, true)
	else:
		AudioServer.set_bus_mute(bus_idx, false)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))
	if save:
		save_settings()
	
func on_fullscreen_toggled(enabled:bool):
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	save_settings()
	
func on_back_pressed():
	if panel2.visible == true:
		on_off(panel1, true)
	else:
		hide()
		closed.emit()
	
func save_settings():
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", master_volume.value)
	cfg.set_value("audio", "SFX_volume", sfx_volume.value)
	cfg.set_value("audio", "Music_volume", music_volume.value)
	cfg.set_value("video", "fullscreen", fullscreen.button_pressed)
	cfg.save(SETTINGS_PATH)
	
func load_settings():
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	var vol: float = cfg.get_value("audio", "master_volume", master_volume.value) if err == OK else 0.8
	var sfx_vol: float = cfg.get_value("audio", "sfx_volume", sfx_volume.value) if err == OK else 0.8
	var music_vol: float = cfg.get_value("audio", "music_volume", music_volume.value) if err == OK else 0.8
	var is_fullscreen:bool = cfg.get_value("video", "fullscreen", fullscreen.button_pressed) if err == OK else true
	
	master_volume.set_value_no_signal(vol) 
	sfx_volume.set_value_no_signal(sfx_vol) 
	music_volume.set_value_no_signal(music_vol)
	fullscreen.set_pressed_no_signal(is_fullscreen) 
	apply_wo_saving(music_vol, sfx_vol, vol, is_fullscreen) 
	settings_loaded.emit()
	
func apply_wo_saving(music_vol:float, sfx_vol:float, vol:float, is_fullscreen:bool):
	on_volume_changed( sfx_vol, "SFX", false)
	on_volume_changed(vol, "Master", false)
	on_volume_changed(music_vol, "SFX", false)
	var target = DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target:
		DisplayServer.window_set_mode(target)
		
func on_controls_pressed():
	on_off(panel2, true)
	
func on_off(panel:PanelContainer, on:bool):
	var opposite_panel
	if panel == panel1:
		opposite_panel = panel2
	else:
		opposite_panel = panel1
	panel.visible = on
	for child in panel.get_children():
		if child is not Button or Slider:
			child.visible = on
		else:
			child.disabled = !on
	opposite_panel.visible = !on
	for child in opposite_panel.get_children():
		if child is not Button or Slider:
			child.visible = !on
		else:
			child.disabled = on
	
