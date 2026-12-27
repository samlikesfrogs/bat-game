@tool
class_name DialogueItem extends Node

@export var npc_data:NPCResource

var editor_selection:EditorSelection
var complete_dialogue:DialogueSystem

func _ready() -> void:
	if Engine.is_editor_hint():
		editor_selection=EditorInterface.get_selection()
		editor_selection.selection_changed.connect(on_selection_changed)
		return
	check_npc_data()
	
func on_selection_changed():
	pass
	
func check_npc_data():
	if npc_data == null:
		var p = self
		var checking:bool = true
		while checking:
			p = p.get_parent()
			if p:
				if p is NPC and p.npc_resource:
					npc_data = p.npc_resource
					checking = false
			else:
				checking = false
