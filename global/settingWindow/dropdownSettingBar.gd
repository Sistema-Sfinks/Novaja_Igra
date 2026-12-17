extends HBoxContainer
class_name dropdownSettingBar

@export var propertyName:String
@export var nameLabel:Label
@export var dropdown:OptionButton
signal Mysignal

var sizeOfItems:int = 0

func _ready()->void:
	nameLabel.text = propertyName
	dropdown.item_selected.connect(noticeSelected)
	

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
	Mysignal.emit(selectedMeta)
