extends HBoxContainer

@onready var ammo_bars: Array[Node]=get_children()
var last_ammo:int = -1

func _ready() -> void:
	var player := get_parent()
	if player:
		player.shots_fired.connect(on_shoot)
		for bar in ammo_bars:
			bar.pivot_offset=bar.size/2.0
		last_ammo=player.ammo

func on_shoot(ammo:int, max_ammo:int, progress:float):
	if last_ammo != -1 and ammo>last_ammo:
		var refilled_index := ammo -1
		if refilled_index >= 0 and refilled_index<ammo_bars.size():
			ammo_bars[refilled_index].pivot_offset = ammo_bars[refilled_index].size/2.0
			ammo_bars[refilled_index].scale = Vector2(1.5, 1.5)
			var tween := create_tween()
			tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(ammo_bars[refilled_index], "scale", Vector2.ONE, 0.2)
	last_ammo = ammo
	for i in range(ammo_bars.size()):
		var bar := ammo_bars[i]
		if not bar:
			continue
		
		bar.visible = (i<max_ammo) 
		if i<ammo:
			bar.value = 1.0
		elif i == ammo:
			bar.value = progress
		else:
			bar.value = 0.0
		
func _process(_delta: float) -> void:
	if get_tree().current_scene.scene_file_path=="res://rooms/room_town.tscn":
		self.visible = false
	else:
		self.visible = true
