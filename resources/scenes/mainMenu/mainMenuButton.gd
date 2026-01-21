extends HBoxContainer

var myConnectedFunc:Callable

func callMyFunction():
	myConnectedFunc.call()

func _on_button_pressed():
	callMyFunction()
