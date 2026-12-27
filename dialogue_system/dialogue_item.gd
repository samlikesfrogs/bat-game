@tool
class_name DialogueItem extends Node

@export var npc_data:NPCResource

var editor_selection:EditorSelection
var example_dialogue:DialogueSystem

func _ready() -> void:
	if Engine.is_editor_hint():
		editor_selection=EditorInterface.get_selection()
		editor_selection.selection_changed.connect(on_selection_changed)
		return
	check_npc_data()
	
func on_selection_changed():
	if editor_selection==null:
		return
	var selected = editor_selection.get_selected_nodes()
	if example_dialogue!=null:
		example_dialogue.queue_free()
	if not selected.is_empty():
		if self == selected[0]:
			example_dialogue = load("res://dialogue_system/dialogue_manager.tscn").instantiate() as DialogueSystem
			if example_dialogue==null:
				return
			self.add_child(example_dialogue)
			example_dialogue.offset = get_parent_global_position() + Vector2(-320, -530)
			check_npc_data()
			set_editor_display()
			
func get_parent_global_position() -> Vector2:
	var p = self
	var checking:bool = true
	while checking:
		p = p.get_parent()
		if p:
			if p is Node2D:
				return p.global_position
		else:
			checking = false
	return Vector2.ZERO
	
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
				
func set_editor_display():
	pass
	
	
