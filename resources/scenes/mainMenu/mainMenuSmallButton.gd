extends Control

var myConnectedFunc:Callable

func callMyFunction():
	myConnectedFunc.call()


func _on_button_pressed():
	callMyFunction()
