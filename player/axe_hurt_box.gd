class_name AxeHurtBox extends HurtBox

func _process(_delta: float) -> void:
	pass
	
func _on_area_entered(a: Area2D) -> void:
	print("area entered")
	if a is TreeHitBox:
		print("a is tree hit box")
		a.TakeDamage(self)
