class_name AxeHurtBox extends HurtBox

func _can_damage(a:Area2D) -> bool:
	return a is TreeHitBox
