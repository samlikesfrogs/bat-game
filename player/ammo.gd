extends HBoxContainer

@onready var ammo_bars: Array[Node]=get_children()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player := get_parent()
	if player:
		player.shots_fired.connect(on_shoot)

func on_shoot(ammo:int, max_ammo:int, progress:float):
	for i in range(ammo_bars.size()):
		var bar := ammo_bars[i]
		if not bar:
			continue
		
		bar.visible = (i<max_ammo) #if max_ammo is increasable at some point, add more guys to the container
		if i<ammo:
			bar.value = 1.0
		elif i == ammo:
			bar.value = progress
		else:
			bar.value = 0.0
		
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
