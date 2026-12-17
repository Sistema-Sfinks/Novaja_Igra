extends settingBar
class_name dropdownSettingBar

@export var propertyName:String
@export var setting:arraySettingResource
@onready var dropdown:OptionButton = $"%dropdown"

func _ready()->void:
	nameLabel.text = propertyName
	dropdown.item_selected.connect(noticeSelected)

func noticeSelected(index):
	setting.apply(index)





signal Mysignal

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
