extends CheckButton

@export var normal_checked: Texture2D
@export var normal_unchecked: Texture2D
@export var focused_checked: Texture2D
@export var focused_unchecked: Texture2D

func _ready() -> void:
	focus_entered.connect(update_visuals)
	focus_exited.connect(update_visuals)
	toggled.connect(func(_pressed): update_visuals())
	update_visuals()

func update_visuals() -> void:
	var focused := has_focus()
	add_theme_icon_override("checked", focused_checked if focused else normal_checked)
	add_theme_icon_override("unchecked", focused_unchecked if focused else normal_unchecked)
