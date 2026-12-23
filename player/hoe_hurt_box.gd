class_name HoeHurtBox extends HurtBox

func _can_damage(a:Area2D) -> bool:
	print(a is TillSpotHitBox)
	return a is TillSpotHitBox
