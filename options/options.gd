extends CanvasLayer


signal closed
signal settings_loaded

const BUTTON_THEME = preload("uid://bvait1tcdvu8d")
const FONT = preload("uid://c1tpdh11d0q75")
const SETTINGS_PATH := "user://settings.cfg"
const REBINDABLE_ACTIONS := {
	"Move Up": "up",
	"Move Left": "left",
	"Move Down": "down",
	"Move Right": "right",
	"Open Inventory": "inventory",
	"Interact/Speak": "interact",
	"Attack/Use Tool": "attack",
	"Dash":"dash"
}

enum DeviceType {KEYBOARD, GAMEPAD}

@onready var rebind_list: VBoxContainer = $Control/PanelContainer2/MarginContainer/ScrollContainer/RebindList
@onready var master_volume: HSlider = $Control/PanelContainer/MarginContainer/GridContainer/TextureProgressBar/HSlider
@onready var sfx_volume: HSlider = $Control/PanelContainer/MarginContainer/GridContainer/TextureProgressBar2/HSlider
@onready var music_volume: HSlider = $Control/PanelContainer/MarginContainer/GridContainer/TextureProgressBar3/HSlider
@onready var fullscreen: CheckButton = $Control/PanelContainer/MarginContainer/GridContainer/CheckButton
@onready var back: Button = $Control/PanelContainer/MarginContainer/GridContainer/Button
@onready var back2: Button = $Control/PanelContainer2/MarginContainer/HBoxContainer/Button
@onready var controls: Button = $Control/PanelContainer/MarginContainer/GridContainer/Button2
@onready var panel1: PanelContainer = $Control/PanelContainer
@onready var panel2: PanelContainer = $Control/PanelContainer2
@onready var reset: Button = $Control/PanelContainer2/MarginContainer/HBoxContainer/Button2

var default_bindings:Dictionary = {}
var device_to_remap:DeviceType = DeviceType.KEYBOARD
var action_to_remap:String = ""
var active_button:Button = null

func _ready() -> void:
	self.visible = false
	cache_default_bindings()
	
	for child in $Control/PanelContainer/MarginContainer/GridContainer.get_children():
		if child is TextureProgressBar:
			var child2:HSlider = child.get_child(0)
			child2.drag_started.connect(play_click)
			child2.drag_ended.connect(play_hover)

	master_volume.value_changed.connect(on_volume_changed.bind("Master", true))
	sfx_volume.value_changed.connect(on_volume_changed.bind("SFX", true))
	music_volume.value_changed.connect(on_volume_changed.bind("Music", true))
	
	for child in $Control/PanelContainer/MarginContainer/GridContainer.get_children():
		if child is Button:
			child.mouse_entered.connect(child.grab_focus)
			child.focus_entered.connect(play_hover)
	for child in $Control/PanelContainer2/MarginContainer/HBoxContainer.get_children():
		if child is Button:
			child.mouse_entered.connect(child.grab_focus)
			child.focus_entered.connect(play_hover)
			
	fullscreen.toggled.connect(on_fullscreen_toggled)
	back.pressed.connect(on_back_pressed)
	back2.pressed.connect(on_back_pressed)
	controls.pressed.connect(on_controls_pressed)
	reset.pressed.connect(on_reset_pressed)
	
	self.visibility_changed.connect(on_visibility_changed)
	
	load_settings()
	build_rebind_rows()
	
func on_visibility_changed():
	on_off(panel1, true)
	await get_tree().process_frame
	await get_tree().process_frame
	back.grab_focus()
	
func cache_default_bindings():
	default_bindings.clear()
	for action_name in REBINDABLE_ACTIONS.values():
		var action_setting:Dictionary = ProjectSettings.get_setting("input/"+action_name,{})
		var events_copy:Array[InputEvent] = []
		for event in action_setting.get("events", []):
			if event is InputEvent:
				events_copy.append(event.duplicate())
		default_bindings[action_name] = events_copy
		
func build_rebind_rows():
	for child in rebind_list.get_children():
		child.queue_free()
		
	var header := HBoxContainer.new()
	var action_header:= Label.new()
	action_header.text = "Action"
	action_header.size_flags_horizontal = Control.SIZE_EXPAND
	action_header.add_theme_font_override("font", FONT)
	action_header.add_theme_font_size_override("font_size", 8)
	var keyboard_header := Label.new()
	keyboard_header.text = "Keyboard/Mouse"
	keyboard_header.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	keyboard_header.add_theme_font_override("font", FONT)
	keyboard_header.add_theme_font_size_override("font_size", 8)
	var gamepad_header := Label.new()
	gamepad_header.text = "Gamepad"
	gamepad_header.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	gamepad_header.add_theme_font_override("font", FONT)
	gamepad_header.add_theme_font_size_override("font_size", 8)
	header.add_child(action_header)
	if PlayerManager.using_controller:
		header.add_child(gamepad_header)
	else:
		header.add_child(keyboard_header)
	
	for label_text in REBINDABLE_ACTIONS:
		var action_name:String = REBINDABLE_ACTIONS[label_text]
		var row := HBoxContainer.new()
		var label = Label.new()
		label.text = label_text
		label.add_theme_color_override("font_color", Color("560a28ff"))
		label.add_theme_font_override("font", FONT)
		label.add_theme_font_size_override("font_size", 8)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var keyboard_button = Button.new()
		keyboard_button.text = get_binding_text(action_name, DeviceType.KEYBOARD)
		keyboard_button.mouse_entered.connect(keyboard_button.grab_focus)
		keyboard_button.focus_entered.connect(play_hover)
		keyboard_button.pressed.connect(start_rebind.bind(action_name, DeviceType.KEYBOARD, keyboard_button))
		keyboard_button.theme = BUTTON_THEME
		keyboard_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var gamepad_button = Button.new()
		gamepad_button.text = get_binding_text(action_name, DeviceType.GAMEPAD)
		gamepad_button.focus_entered.connect(play_hover)
		gamepad_button.pressed.connect(start_rebind.bind(action_name, DeviceType.GAMEPAD, gamepad_button))
		gamepad_button.theme = BUTTON_THEME
		gamepad_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		row.add_child(label)
		if PlayerManager.using_controller:
			row.add_child(gamepad_button)
		else:
			row.add_child(keyboard_button)
		rebind_list.add_child(row)

func get_binding_text(action_name:String, device:DeviceType) -> String:
	for event in InputMap.action_get_events(action_name):
		if is_device_event(event, device):
			return format_event_name(event)
	return "unbound"
			
func format_event_name(event:InputEvent) -> String:
	if event is InputEventJoypadMotion:
		var dir := "+" if event.axis_value > 0 else "-"
		return "Axis %d (%s)" %[event.axis, dir]
	else:
		return event.as_text().trim_suffix(" - Physical")
		
func is_device_event(event:InputEvent, device:DeviceType):
	if device == DeviceType.KEYBOARD:
		return event is InputEventKey or event is InputEventMouseButton
	else:
		return event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.5)

func start_rebind(action_name:String, device:DeviceType, _button:Button):
	play_click()
	action_to_remap = action_name
	device_to_remap = device
	active_button = _button
	_button.text = "press any key" if device == DeviceType.KEYBOARD else "press any button"
	
func _input(event: InputEvent) -> void:
	if action_to_remap == "":
		return
	if event is InputEventMouseMotion or not event.is_pressed():
		return
	#way to cancel??
	if not is_device_event(event, device_to_remap):
		return
	if event is InputEventJoypadMotion:
		event = event.duplicate()
		event.axis_value = sign(event.axis_value)
	for existing_binding in InputMap.action_get_events(action_to_remap):
		if is_device_event(existing_binding, device_to_remap):
			InputMap.action_erase_event(action_to_remap, existing_binding)
	InputMap.action_add_event(action_to_remap, event)
	active_button.text = get_binding_text(action_to_remap, device_to_remap)
	action_to_remap=""
	active_button = null
	get_viewport().set_input_as_handled()
	save_settings()
	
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
	play_click()
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	save_settings()
	
func on_back_pressed():
	play_click()
	if panel2.visible == true:
		on_off(panel1, true)
		await get_tree().process_frame
		await get_tree().process_frame
		controls.grab_focus()
	else:
		hide()
		closed.emit()
	
func save_settings():
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", master_volume.value)
	cfg.set_value("audio", "sfx_volume", sfx_volume.value)
	cfg.set_value("audio", "music_volume", music_volume.value)
	cfg.set_value("video", "fullscreen", fullscreen.button_pressed)
	for action_name in REBINDABLE_ACTIONS.values():
		cfg.set_value("controls", action_name, InputMap.action_get_events(action_name))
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
	for action_name in REBINDABLE_ACTIONS.values():
		if cfg.has_section_key("controls", action_name):
			var saved_events: Array = cfg.get_value("controls", action_name, [])
			InputMap.action_erase_events(action_name)
			for event in saved_events:
				if event is InputEvent:
					InputMap.action_add_event(action_name, event)
	settings_loaded.emit()
	
func apply_wo_saving(music_vol:float, sfx_vol:float, vol:float, is_fullscreen:bool):
	on_volume_changed( sfx_vol, "SFX", false)
	on_volume_changed(vol, "Master", false)
	on_volume_changed(music_vol, "Music", false)
	var target = DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target:
		DisplayServer.window_set_mode(target)
		
func on_controls_pressed():
	on_off(panel2, true)
	await get_tree().process_frame
	await get_tree().process_frame
	back2.grab_focus()
	
func on_reset_pressed():
	play_click()
	action_to_remap=""
	active_button=null
	for action_name in default_bindings:
		InputMap.action_erase_events(action_name)
		for event in default_bindings[action_name]:
			InputMap.action_add_event(action_name, event.duplicate())
	build_rebind_rows()
	save_settings()
	reset.grab_focus()
	
func on_off(panel, on:bool):
	var opposite_panel := panel2 if panel == panel1 else panel1
	panel.visible = on
	for child in panel.get_children():
		if child is Button or child is Slider:
			child.disabled = !on
	opposite_panel.visible = !on
	for child in opposite_panel.get_children():
		if child is Button or child is Slider:
			child.disabled = on
	
func play_click():
	$sfx_click.play()
	
func play_hover(_value_changed:bool=false):
	$sfx_hover.play()
