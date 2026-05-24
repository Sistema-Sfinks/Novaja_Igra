extends HBoxContainer
class_name dropdownSettingBar

@onready var dropdown = $dropdown
var myConnectedFunc:Callable

var sizeOfItems:int = 0

func reloadItems(RDict:Dictionary[String, Variant]):
	dropdown.clear()
	sizeOfItems = 0
	for i in RDict:
		addItem(i, RDict[i])

func addItem(receivedString:String, receivedThing):
	dropdown.add_item(receivedString, sizeOfItems)
	dropdown.set_item_metadata(dropdown.get_item_id(sizeOfItems), receivedThing)
	sizeOfItems += 1

func noticeSelected(index):
	var selectedMeta = dropdown.get_item_metadata(index)
	myConnectedFunc.call(selectedMeta)

func _on_dropdown_item_selected(index):
	noticeSelected(index)
