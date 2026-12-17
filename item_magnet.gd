class_name ItemMagnet extends Area2D
var items:Array[InventoryItem]=[]
var speeds:Array[float] = []

@export var magnet_strength:float = 1.0


func _ready() -> void:
	area_entered.connect(_on_area_enter)
	
func _on_area_enter(a:Area2D):
	if a.get_parent() is InventoryItem:
		var new_item = a.get_parent() as InventoryItem
		items.append(new_item)
		speeds.append(magnet_strength)
