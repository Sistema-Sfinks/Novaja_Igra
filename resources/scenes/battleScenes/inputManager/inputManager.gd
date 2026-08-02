extends Node
class_name inputManager
class callableArray:
	var actions:Array[Callable]

var on_action:Dictionary[String, callableArray]
func subscribeInput(inputName:String, Raction:Callable):
	if (on_action.has(inputName) == false):
		on_action[inputName] = callableArray.new()
	on_action[inputName].append(Raction)
	
