@tool
class_name DialogueItem extends Node

@export var npc_data:NPCResource


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	check_npc_data()
	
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
