class_name TreeHitBox extends HitBox

func TakeDamage(hurt_box:HurtBox)-> void:
	print("damaged emitted")
	Damaged.emit(hurt_box)
