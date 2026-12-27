@tool
class_name DialogueBranch extends DialogueItem

@export var text:String = "placeholder text":set = set_text

var dialogue_items:Array[DialogueItem]

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	for child in get_children():
		if child is DialogueItem:
			dialogue_items.append(child)

func set_editor_display():
	var p = get_parent()
	if p is DialogueChoice:
		set_based_on_sibling()
		if p.dialogue_branches.size()<2:
			return
		else:
			example_dialogue.set_dialogue_choice(p as DialogueChoice)
		
func set_based_on_sibling():
	var p = get_parent() #dialoguebranch
	var pp = p.get_parent() #dialoguechoice
	var i = p.get_index()
	var _text = pp.get_child(i-1)
	if _text is DialogueText:
		example_dialogue.set_dialogue_text(_text)
		example_dialogue.content.visisble_characters = -1
		
func set_text(value:String):
	text = value
	if Engine.is_editor_hint():
		if example_dialogue != null:
			set_editor_display()
