extends CanvasLayer
@onready var rect = $Control/ColorRect
var fade_time := 0.7

func fade_in():
	rect.modulate = Color(0.0, 0.0, 0.0, 0.0)
	var tween := create_tween()
	tween.tween_property(rect, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.7) 
	await tween.finished
func fade_out():
	rect.modulate = Color(0.0, 0.0, 0.0, 1.0)
	var tween:= create_tween()
	if RoomManager.first_time:
		fade_time = 1.4
	else:
		fade_time = 0.7
	tween.tween_property(rect, "modulate", Color(0.0, 0.0, 0.0, 0.0), fade_time) 
