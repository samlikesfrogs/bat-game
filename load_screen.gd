extends Node2D
@onready var new_game_button: Button = $Control/new_game
@onready var continue_button: Button = $Control/continue
@onready var options_button: Button = $Control/options
@onready var quit_button: Button = $Control/quit
const START_LEVEL:String = "res://rooms/room_town.tscn"

# Called when the node enters the scene tree for the first time.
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
	InventoryManager.process_mode = Node.PROCESS_MODE_ALWAYS
	PlayerManager.unparent_player(self)
	await ($sfx_click.finished)
	queue_free()

func setup_load_screen():
	PlayerManager.player.visible = false
	$Control.mouse_filter=Control.MOUSE_FILTER_PASS
	if get_tree().current_scene.scene_file_path != "res://load_screen.tscn":
		get_tree().change_scene_to_file("res://load_screen.tscn")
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
	if PlayerManager.using_controller:
		new_game_button.grab_focus()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	PlayerManager.player.inventory_ui.process_mode = Node.PROCESS_MODE_DISABLED
	InventoryManager.process_mode = Node.PROCESS_MODE_DISABLED
	

func new_game():
	new_game_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$sfx_click.play()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	RoomManager.prev_id = -1
	RoomManager.current_id = -1
	RoomManager.id = 0
	RoomManager.rooms = {}
	RoomManager.room_transitions = {}
	PlayerManager.player_spawn_point(Vector2(283.0, -25.0))
	PlayerManager.set_health(12, 12)
	SaveManager.current_save["room_spawns"] = {}
	for i in InventoryManager.inventory.size():
		InventoryManager.inventory[i] = null
	SaveManager.save_game()
	RoomManager.load_level(START_LEVEL, "", Vector2.ZERO, false)
	await RoomManager.room_load_start
	PlayerManager.player.visible=true
	PlayerManager.player.inventory_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	DifferentName.visible = true
	pass

func continue_game():
	continue_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$sfx_click.play()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	SaveManager.load_game()
	await RoomManager.room_load_start
	PlayerManager.player.visible=true
	PlayerManager.player.inventory_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	DifferentName.visible = true
	pass

func show_options():
	options_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
	print("options pressed")
	$sfx_click.play()

func quit_game():
	$CanvasLayer/Control.mouse_filter=Control.MOUSE_FILTER_IGNORE
	get_tree().quit()
	
func _on_focus_entered():
	$sfx_hover.play()
