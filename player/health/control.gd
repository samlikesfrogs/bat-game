extends Control
@onready var sfx_click: AudioStreamPlayer2D = $"../gameover/sfx_click"
@onready var sfx_hover: AudioStreamPlayer2D = $"../gameover/sfx_hover"
@onready var gun: Button = $toolbar2/HFlowContainer/gun
@onready var axe: Button = $toolbar2/HFlowContainer/axe
@onready var hoe: Button = $toolbar2/HFlowContainer/hoe
@onready var pickaxe: Button = $toolbar2/HFlowContainer/pickaxe
@onready var container: HFlowContainer = $toolbar2/HFlowContainer


func _ready() -> void:
	for child in container.get_children():
		child.mouse_entered.connect(child.grab_focus)
		child.focus_entered.connect(_on_focus_entered)
	RoomManager.room_load_end.connect(on_room_load_end)
	move_to_slot(gun)

func on_room_load_end():
	if get_tree().current_scene:
		if get_tree().current_scene.scene_file_path == "res://rooms/room_town.tscn":
			self.visible = false
			for child in container.get_children():
				child.disabled = true
		else:
			self.visible = true
			for child in container.get_children():
				child.disabled = false
			
func _unhandled_input(event: InputEvent) -> void:
	if not get_tree().paused:
		var focus
		if event is InputEventJoypadButton:
			for button in container.get_children():
				if button.button_pressed == true:
					focus = button
					print(focus)
			if event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				move_to_slot(focus.get_node(focus.focus_neighbor_bottom))
			elif event.button_index == JOY_BUTTON_LEFT_SHOULDER:
				move_to_slot(focus.get_node(focus.focus_neighbor_top))
	if Input.is_action_just_pressed("first slot"):
		move_to_slot(gun)
	if Input.is_action_just_pressed("second slot"):
		move_to_slot(axe)
	if Input.is_action_just_pressed("third slot"):
		move_to_slot(hoe)
	if Input.is_action_just_pressed("fourth slot"):
		move_to_slot(pickaxe)
	
func move_to_slot(slot):
	for child in container.get_children():
		if child.name != slot.name:
			child.button_pressed = false
		slot.button_pressed = true
		slot.pressed.emit()
func _on_focus_entered():
	sfx_hover.play()
