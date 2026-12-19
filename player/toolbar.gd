extends CanvasLayer

func on_room_load_end():
	if self.visible == false:
		self.visible = true
