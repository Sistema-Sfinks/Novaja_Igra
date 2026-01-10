extends HBoxContainer
@onready var dropdown = $dropdown
var myConnectedFunc:Callable

func addItem(receivedString):
	dropdown.add_item(receivedString)

func noticeChange(index):
	var newString = dropdown.get_item_text(index)
	myConnectedFunc.call(newString)

func _on_dropdown_item_selected(index):
	noticeChange(index)
