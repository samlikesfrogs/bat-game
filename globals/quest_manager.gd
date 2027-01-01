extends Node

signal quest_updated(q:QuestResource)

const QUEST_DATA_LOCATION:String = "res://quests/"

var quests:Array[QuestResource]
var current_quests:Array=[{title = "testquest", is_complete = false, completed_steps = [" "]}]

func _ready() -> void:
	gather_quest_data()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("test"):
		#print(find_quest(load("res://quests/testquest.tres") as QuestResource))
		#print(find_quest_by_title("testquest"))
		#print(find_quest_index_by_title("testquest"))
		print(current_quests)
		update_quest("testquest", "", true)
		print(current_quests)
		pass
		
func gather_quest_data():
	var quest_files = DirAccess.get_files_at(QUEST_DATA_LOCATION)
	quests.clear()
	for quest in quest_files:
		quests.append(load(QUEST_DATA_LOCATION+"/"+quest) as QuestResource)
	#print(quests.size())
	#print(quests)
		
func find_quest(_quest:QuestResource)->Dictionary:
	for quest in current_quests:
		if quest.title == _quest.title:
			return quest
	return {title = "not found", is_complete=false, completed_steps = [" "]}
	
func find_quest_by_title(_title:String)->QuestResource:
	for quest in quests:
		if quest.title == _title:
			return quest
	return null
	
func find_quest_index_by_title(_title:String)-> int:
	for i in current_quests.size():
		if current_quests[i].title == _title:
			return i
	return -1
	
func update_quest(_title:String, _completed_step:String = "", _is_complete:bool = false):
	var quest_index:int = find_quest_index_by_title(_title)
	if quest_index == -1:
		var new_quest:Dictionary = {title = _title, is_complete = _is_complete, completed_steps = []}
		if _completed_step!="":
			new_quest.completed_steps.append(_completed_step)
		current_quests.append(new_quest)
		quest_updated.emit(new_quest)
	else:
		var quest = current_quests[quest_index]
		if _completed_step!=""and quest.completed_steps.has(_completed_step)==false:
			quest.completed_steps.append(_completed_step)
			pass
		if quest.is_complete == false:
			quest.is_complete = _is_complete
		quest_updated.emit(quest)
		if quest.is_complete == true:
			give_rewards(find_quest_by_title(_title))
		
		
func give_rewards(_quest:QuestResource):
	for i in _quest.reward_items:
		var new_item = {
			"quantity":1,
			"type":i["type"],
			"name":i["name"],
			"function":i["function"],
			"texture":i["texture"],
			"scene":preload("res://inventory/inventory_item.tscn")
		}
		InventoryManager.add_item(new_item)
