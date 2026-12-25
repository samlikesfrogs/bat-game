@tool
class_name DialogueChoice extends DialogueItem

var dialogue_branches:Array[DialogueBranch]

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	for child in get_children():
		if child is DialogueBranch:
			dialogue_branches.append(child)

func _get_configuration_warnings() -> PackedStringArray:
	if check_for_branches() == false:
		return ["needs >= 2 branches"]
	else:
		return []
		
func check_for_branches() ->bool:
	var count:int = 0
	for child in get_children():
		if child is DialogueItem:
			count += 1
			if count > 1:
				return true
	return false
