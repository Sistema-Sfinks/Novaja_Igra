extends Node
##오토로드

var resolution:Vector2i = Vector2i(1152, 648)
var resolutions:Dictionary[String, Variant]
var fullscreen:bool = false

signal on_addResolution
func addResolution(receivedVector:Vector2i):
	var asString = Utils.vector2iToString(receivedVector)
	resolutions[asString] = receivedVector
	
	on_addResolution.emit()

signal on_setResolution
func setResolution(receivedThing:Vector2i):
	var newVector:Vector2i = receivedThing
	DisplayServer.window_set_size(receivedThing)
	resolution = receivedThing
	
	on_setResolution.emit()
	
signal on_setFullscreen	
func setFullscreen(isTrue):
	if (isTrue): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	on_setFullscreen.emit()
