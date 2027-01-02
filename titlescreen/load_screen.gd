extends Node2D
@onready var new_game_button: Button = $Control/new_game
@onready var continue_button: Button = $Control/continue
@onready var options_button: Button = $Control/options
@onready var quit_button: Button = $Control/quit
const START_LEVEL:String = "res://rooms/room scenes/room_farm.tscn"

func _ready() -> void:
	PlayerManager.set_as_parent(self)
	get_tree().paused = true
	DifferentName.visible = false
	if SaveManager.get_save_file() == null:
		continue_button.disabled = true
		continue_button.mouse_filter= Control.MOUSE_FILTER_IGNORE
	else:
		continue_button.disabled = false
		continue_button.mouse_filter=Control.MOUSE_FILTER_PASS
	RoomManager.room_load_start.connect(_free_load_screen)
	setup_load_screen()
	
func _free_load_screen():
	PlayerManager.player.process_mode=Node.PROCESS_MODE_PAUSABLE
	for child in PlayerManager.player.inventory_ui.get_children():
		if child is Button:
			child.disabled = false
	PlayerManager.player.inventory_ui.process_mode=Node.PROCESS_MODE_ALWAYS
	InventoryManager.process_mode = Node.PROCESS_MODE_ALWAYS
	PlayerManager.unparent_player(self)
	await ($sfx_click.finished)
	queue_free()

func setup_load_screen():
	PlayerManager.player.inventory_ui.process_mode=Node.PROCESS_MODE_DISABLED
	PlayerManager.player.process_mode=Node.PROCESS_MODE_DISABLED
	PlayerManager.player.visible = false
	DifferentName.visible = false
	PlayerManager.set_as_parent(self)
	for child in $Control.get_children():
		if child is Button:
			child.mouse_entered.connect(child.grab_focus) 
			child.focus_entered.connect(_on_focus_entered)
	MusicManager.play_music(MusicManager.menu)
	new_game_button.pressed.connect(new_game)
	continue_button.pressed.connect(continue_game)
	options_button.pressed.connect(show_options)
	quit_button.pressed.connect(quit_game)
	for child in PlayerManager.player.inventory_ui.get_children():
		if child is Button:
			child.disabled = true
	InventoryManager.process_mode = Node.PROCESS_MODE_DISABLED
	if not PlayerManager.using_controller:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		$Control.mouse_filter=Control.MOUSE_FILTER_PASS
	else:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		$Control.mouse_filter=Control.MOUSE_FILTER_IGNORE
	await get_tree().process_frame
	await get_tree().process_frame
	$Control.get_child(0).grab_focus.call_deferred()
	await RoomManager.room_load_end

func new_game():
	new_game_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$sfx_click.play()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	RoomManager.prev_id = -1
	RoomManager.current_id = -1
	RoomManager.id = 0
	RoomManager.room_data = {}
	PlayerManager.set_health(12, 12)
	for i in InventoryManager.inventory.size():
		InventoryManager.inventory[i] = null
	SaveManager.save_game()
	RoomManager.load_level(START_LEVEL, "", Vector2.ZERO, false)
	await RoomManager.room_load_start
	PlayerManager.player.visible=true
	DifferentName.visible = true
	pass

func continue_game():
	continue_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$sfx_click.play()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	SaveManager.load_game()
	await RoomManager.room_load_start
	PlayerManager.player.visible=true
	DifferentName.visible = true
	pass

func show_options():
	options_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$sfx_click.play()
	var options = load("res://options.tscn").instantiate()
	options.closed.connect(hide_options)
	await get_tree().process_frame
	await get_tree().process_frame
	add_child(options)
	options.visible = true

func hide_options():
	options_button.mouse_filter=Control.MOUSE_FILTER_PASS
	await get_tree().process_frame
	await get_tree().process_frame
	options_button.grab_focus()
	
func quit_game():
	$Control.mouse_filter=Control.MOUSE_FILTER_IGNORE
	get_tree().quit()
	
func _on_focus_entered():
	$sfx_hover.play()
	
func _unhandled_input(event: InputEvent) -> void:
	if get_viewport().gui_get_focus_owner() == null:
		if event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
			new_game_button.grab_focus()
			get_viewport().set_input_as_handled()
