class_name GUIButton extends Button

func _ready() -> void:
	focus_entered.connect(_sync_hover_to_focus)
	focus_exited.connect(_reset_hover_to_normal)
	
	if has_focus():
		_sync_hover_to_focus()

func _sync_hover_to_focus() -> void:
	var focus_color := get_theme_color("font_focus_color")
	add_theme_color_override("font_hover_color", focus_color)
	add_theme_color_override("font_hover_pressed_color", focus_color)

func _reset_hover_to_normal() -> void:
	var normal_color := get_theme_color("font_color")
	add_theme_color_override("font_hover_color", normal_color)
	remove_theme_color_override("font_hover_pressed_color")
