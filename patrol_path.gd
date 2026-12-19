@tool
class_name PatrolPath extends Node2D

@export var wait_time:float=0.0:
	set(value):
		wait_time = value
		update_wait_time_label()
var target_pos:Vector2=Vector2.ZERO

func _ready() -> void:
	target_pos = global_position
	update_wait_time_label()
	if Engine.is_editor_hint():
		return
	$ColorRect.queue_free()
	
func update_label(string:String):
	$ColorRect/Label.text = string

func update_wait_time_label():
	if Engine.is_editor_hint():
		$ColorRect/Label2.text = "wait: "+ str(snappedf(wait_time, 0.1))+ "s"

func update_line(next_location:Vector2):
	var line:Line2D = $ColorRect/Line2D
	line.set_point_position(1, next_location-position)
