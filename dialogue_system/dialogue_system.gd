@tool
class_name DialogueSystem extends CanvasLayer

@onready var dialogue_ui: Control = $DialogueUI
@onready var content: RichTextLabel = $DialogueUI/PanelContainer/RichTextLabel
@onready var name_label: Label = $DialogueUI/Label
@onready var dialogue_progress: PanelContainer = $DialogueUI/DialogueProgress
@onready var label: Label = $DialogueUI/DialogueProgress/Label
#portrait sprite here eventually 

var is_active:bool = false
var dialogue_items:Array[DialogueItem]
var dialogue_item_index:int = 0

signal finished

func _ready() -> void:
	if Engine.is_editor_hint():
		if get_viewport() is Window:
			get_parent().remove_child(self)
			return
		return
	hide_dialogue()
	
func _unhandled_input(event: InputEvent) -> void:
	if is_active == false:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept"):
		dialogue_item_index += 1
		if dialogue_item_index < dialogue_items.size():
			start_dialogue()
		else:
			hide_dialogue()
			
func show_dialogue(items:Array[DialogueItem]):
	is_active = true
	dialogue_ui.visible = true
	dialogue_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	dialogue_items = items
	dialogue_item_index = 0
	get_tree().paused = true
	await get_tree().process_frame
	start_dialogue()
	pass
	
func hide_dialogue():
	is_active = false
	dialogue_ui.visible = false
	dialogue_ui.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = false
	finished.emit()
	pass
	
func start_dialogue():
	show_dialogue_button(true)
	content.text = dialogue_items[dialogue_item_index].text
	set_dialogue_data(dialogue_items[dialogue_item_index])
	
func set_dialogue_data(d:DialogueItem):
	if d is DialogueText:
		content.text = d.text
	name_label.text = d.npc_data.npc_name
	#portrait_sprite.texture = d.npc_data.portrait 
		
func show_dialogue_button(_is_visible:bool):
	dialogue_progress.visible = _is_visible
	if dialogue_item_index + 1 < dialogue_items.size():
		label.text = "next"
	else:
		label.text = "end"
	
