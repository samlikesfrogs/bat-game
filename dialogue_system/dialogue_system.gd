@tool
class_name DialogueSystem extends CanvasLayer

@onready var dialogue_ui: Control = $DialogueUI
@onready var content: RichTextLabel = $DialogueUI/PanelContainer/RichTextLabel
@onready var name_label: Label = $DialogueUI/Label
@onready var dialogue_progress: PanelContainer = $DialogueUI/DialogueProgress
@onready var label: Label = $DialogueUI/DialogueProgress/Label
@onready var portrait_sprite: DialoguePortrait = $DialogueUI/Control/Sprite2D
@onready var voice_sfx: AudioStreamPlayer = $DialogueUI/voice_sfx
@onready var timer: Timer = $DialogueUI/Timer
@onready var choices: VBoxContainer = $DialogueUI/VBoxContainer

var is_active:bool = false
var text_in_progress:bool = false
var waiting_for_choice:bool = false
var text_speed:float = 0.02
var text_length:int = 0
var plain_text:String
var dialogue_items:Array[DialogueItem]
var dialogue_item_index:int = 0

signal finished
signal letter_added(letter:String)

func _ready() -> void:
	if Engine.is_editor_hint():
		if get_viewport() is Window:
			get_parent().remove_child(self)
			return
		return
	timer.timeout.connect(on_timer_timeout)
	hide_dialogue()
	
func _input(event: InputEvent) -> void:
	if is_active == false:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept"):
		if text_in_progress==true:
			content.visible_characters=text_length
			timer.stop()
			text_in_progress=false
			show_dialogue_button(true)
			return
		elif waiting_for_choice == true:
			return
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
	choices.visible = false
	dialogue_ui.visible = false
	dialogue_ui.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = false
	finished.emit()
	pass
	
func start_dialogue():
	waiting_for_choice=false
	show_dialogue_button(false)
	var data = dialogue_items[dialogue_item_index]
	if data is DialogueText:
		set_dialogue_text(data as DialogueText)
	elif data is DialogueChoice:
		set_dialogue_choice(data as DialogueChoice)
	
func start_timer():
	timer.wait_time = text_speed
	if ".?!".contains(plain_text[content.visible_characters-1]):
		timer.wait_time*=4
	elif ",".contains(plain_text[content.visible_characters-1]):
		timer.wait_time*=2
	timer.start()

func on_timer_timeout():
	content.visible_characters+=1
	if content.visible_characters <= text_length:
		letter_added.emit(plain_text[content.visible_characters-1])
		start_timer()
	else:
		show_dialogue_button(true)
		text_in_progress=false
	
func set_dialogue_text(data:DialogueText):
	content.text = data.text
	choices.visible = false
	name_label.text = data.npc_data.npc_name
	if data.npc_data.portrait:
		portrait_sprite.texture = data.npc_data.portrait 
	portrait_sprite.audio_pitch = data.npc_data.dialog_audio_pitch
	content.visible_characters = 0
	text_length = content.get_total_character_count()
	plain_text=content.get_parsed_text()
	text_in_progress = true
	start_timer()
	
func set_dialogue_choice(data:DialogueChoice):
	choices.visible = true
	waiting_for_choice=true
	for child in choices.get_children():
		child.queue_free()
	for i in data.dialogue_branches.size():
		var new_choice:Button = Button.new()
		new_choice.text = data.dialogue_branches[i].text
		new_choice.pressed.connect(dialogue_choice_made.bind(data.dialogue_branches[i]))
		new_choice.theme = load("res://button_theme.tres")
		choices.add_child(new_choice)
	for child in choices.get_children():
		child.mouse_entered.connect(child.grab_focus)
		child.focus_entered.connect(on_focus_entered)
		child.pressed.connect(on_pressed)
	if Engine.is_editor_hint():
		return
	await get_tree().process_frame
	await get_tree().process_frame
	choices.get_child(0).grab_focus()

func dialogue_choice_made(data:DialogueBranch):
	#play sfx
	choices.visible = false
	show_dialogue(data.dialogue_items)
	pass
	
func show_dialogue_button(_is_visible:bool):
	dialogue_progress.visible = _is_visible
	if dialogue_item_index + 1 < dialogue_items.size():
		label.text = "next >"
	else:
		label.text = "end >"
		
func on_focus_entered():
	$DialogueUI/sfx_hover.play()
	
func on_pressed():
	$DialogueUI/sfx_click.play()
