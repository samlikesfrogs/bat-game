class_name State extends Node
static var player: Player
var state_machine:PlayerStateMachine

func init()-> void:
	pass

func _ready() -> void:
	pass

func Enter() -> void:
	pass
	
func Exit() -> void:
	pass
	
func Process(_delta:float)  -> State:
	return null
	
func Physics(_delta:float)  -> State:
	return null
	
func HandleInput(_event:InputEvent)  -> State:
	return null

func is_shootable_room() -> bool:
	var parts := get_tree().current_scene.scene_file_path.get_file().split("_")
	if parts.size() < 2:
		return false
	var desc := parts[1].trim_suffix(".tscn")
	print(desc)
	if "town store".contains(desc):
		return false
	else:
		return true
