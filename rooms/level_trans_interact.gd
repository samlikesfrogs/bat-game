@tool
class_name LvlTransInteract extends FixedTrans

func _ready() -> void:
	super()
	area_entered.connect(on_area_entered)
	area_exited.connect(on_area_exited)
	
func on_area_entered(_area:Area2D):
	PlayerManager.interact_pressed.connect(player_interact)
	
func on_area_exited(_area:Area2D):
	PlayerManager.interact_pressed.disconnect(player_interact)
	
func player_interact():
	on_player_entered(PlayerManager.player)
	pass
