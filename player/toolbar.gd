extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RoomManager.room_load_end.connect(on_room_load_end)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func on_room_load_end():
	if self.visible == false:
		self.visible = true
