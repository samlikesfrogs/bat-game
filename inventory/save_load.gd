extends Control
@onready var save_button: Button = $GridContainer/Save
@onready var load_button: Button = $GridContainer/Load
@onready var options_button: Button = $GridContainer/Options
@onready var sfx_click: AudioStreamPlayer2D = $sfx_click
@onready var sfx_hover: AudioStreamPlayer2D = $sfx_hover


func _ready() -> void:
	for child in $GridContainer.get_children():
		child.mouse_entered.connect(child.grab_focus)
		child.focus_entered.connect(_on_focus_entered)

func _process(_delta: float) -> void:
	if get_tree().get_nodes_in_group("enemies").size()>0:
		save_button.disabled=true
		save_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
		load_button.disabled=true
		load_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
		$Label.visible = true
	else:
		save_button.disabled=false
		save_button.mouse_filter=Control.MOUSE_FILTER_PASS
		load_button.disabled=false
		load_button.mouse_filter=Control.MOUSE_FILTER_PASS
		$Label.visible = false
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if get_tree().paused == false:
			pass
		else:
			pass
		get_viewport().set_input_as_handled()
	if event is InputEventJoypadButton:
		if event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			if save_button.disabled==true:
				options_button.grab_focus()
			else:
				save_button.grab_focus()

func _on_save_pressed() -> void:
	sfx_click.play()
	if get_tree().paused == false:
		return
	else:
		SaveManager.save_game()

func _on_load_pressed() -> void:
	sfx_click.play()
	if get_tree().paused == false:
		return
	else:
		SaveManager.save_game()
		RoomManager.load_level("res://titlescreen/load_screen.tscn", "", Vector2.ZERO, false, -2)
		await RoomManager.room_load_start
		PlayerManager.player.revive_player()
		
func _on_focus_entered():
	sfx_hover.play()

func _on_options_pressed() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var options = load("res://options.tscn").instantiate()
	#options.closed.connect(hide_options)
	await get_tree().process_frame
	await get_tree().process_frame
	add_child(options)
	options.visible = true
