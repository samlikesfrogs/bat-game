@tool
class_name DialogueSystem extends CanvasLayer
@onready var dialogue_ui: Control = $DialogueUI

var is_active:bool = false

func _ready() -> void:
	if Engine.is_editor_hint():
		if get_viewport() is Window:
			get_parent().remove_child(self)
			return
		return
	hide_dialogue()
	
func _unhandled_input(event: InputEvent) -> void:
	#if is_active == false:
		#return
	if event.is_action_released("test"):
		if is_active == false:
			show_dialogue()
		else:
			hide_dialogue()
			
func show_dialogue():
	is_active = true
	dialogue_ui.visible = true
	dialogue_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	pass
	
func hide_dialogue():
	is_active = false
	dialogue_ui.visible = false
	dialogue_ui.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = false
	pass
