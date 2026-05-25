extends SubViewportContainer
@export var subViewport:SubViewport

func _ready():
	GraphicManager.on_setResolution.append(Callable(self, "resetViewportSize"))
	resetViewportSize()
	
func resetViewportSize():
	subViewport.size.x = GraphicManager.resolution.x
	subViewport.size.y = GraphicManager.resolution.y
