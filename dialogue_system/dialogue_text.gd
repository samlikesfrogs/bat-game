@tool
class_name DialogueText extends DialogueItem

@export_multiline var text:String = "Placeholder text":set = set_text


func set_text(value:String):
	text = value
	if Engine.is_editor_hint():
		if example_dialogue != null:
			set_editor_display()

func set_editor_display():
	example_dialogue.set_dialogue_text(self)
	example_dialogue.content.visible_characters=-1
