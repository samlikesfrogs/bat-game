@tool
class_name DialogueInteract extends Area2D

@export var enabled:bool = true

signal player_interacted
signal finished

var dialogue_items:Array[DialogueItem]

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	area_entered.connect(on_area_entered)	
	area_exited.connect(on_area_exited)
	for child in get_children():
		if child is DialogueItem:
			dialogue_items.append(child)

func on_area_entered(_area:Area2D):
	if enabled == false or dialogue_items.size() == 0:
		return
	PlayerManager.interact_pressed.connect(player_interact)
	
func player_interact():
	player_interacted.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	DialogueManager.show_dialogue(dialogue_items)
	DialogueManager.finished.connect(on_dialogue_finished)
	pass
	
func on_area_exited(_area:Area2D):
	PlayerManager.interact_pressed.disconnect(player_interact)

func on_dialogue_finished():
	DialogueManager.finished.disconnect(on_dialogue_finished)
	finished.emit()
	
func _get_configuration_warnings() -> PackedStringArray:
	if check_for_items() == false:
		return ["requires dialogueitem"]
	else:
		return []	
	
func check_for_items() -> bool:
	for child in get_children():
		if child is DialogueItem:
			return true
	return false
