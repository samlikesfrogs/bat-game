class_name ItemMagnet extends Area2D
var items:Array[InventoryItem]=[]
var speeds:Array[float] = []

@export var magnet_strength:float = 2.0


func _ready() -> void:
	area_entered.connect(_on_area_enter)

func _process(delta: float) -> void:
	for i in range(items.size() -1, -1, -1):
		var item=items[i]
		if item == null:
			items.remove_at(i)
		else:
			speeds[i] += magnet_strength*delta
			item.global_position += item.global_position.direction_to(global_position) * speeds[i]
		
func _on_area_enter(a:Area2D):
	if a.get_parent() is InventoryItem:
		var new_item = a.get_parent() as InventoryItem
		items.append(new_item)
		speeds.append(magnet_strength)
		new_item.set_physics_process(false)
