@tool
class_name DialogueChoice extends DialogueItem

var dialogue_branches:Array[DialogueBranch]

func _ready() -> void:
	super()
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

func set_editor_display():
	set_based_on_sibling()
	if dialogue_branches.size() <2:
		return
	example_dialogue.set_dialogue_choice(self)
	
func set_based_on_sibling():
	var p = get_parent()
	var i = self.get_index()
	var text = p.get_child(i-1)
	if text is DialogueText:
		example_dialogue.set_dialogue_text(text)
		example_dialogue.content.visisble_characters = -1
		
