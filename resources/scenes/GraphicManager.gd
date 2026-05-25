extends Node

var resolution:Vector2i = Vector2i(1152, 648)
var resolutions:Dictionary[String, Variant]
var fullscreen:bool = false

var on_addResolution:Array[Callable]
func addResolution(receivedVector:Vector2i):
	var asString = Utils.vector2iToString(receivedVector)
	resolutions[asString] = receivedVector
	for i in on_addResolution.size():
		if on_addResolution[i].get_object() is dropdownSettingBar:
			on_addResolution[i].call(resolutions)
		else: on_addResolution[i].call()

var on_setResolution:Array[Callable]
func setResolution(receivedThing:Vector2i):
	var newVector:Vector2i = receivedThing
	DisplayServer.window_set_size(receivedThing)
	resolution = receivedThing
	Global.resolution = resolution
	
	for i in on_setResolution.size():
		on_setResolution[i].call()
	
func setFullscreen(isTrue):
	if (isTrue): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
