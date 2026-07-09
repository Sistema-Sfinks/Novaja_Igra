extends SubViewportContainer
class_name subViewportAssembly
@export var subViewport:SubViewport
@export var camera:Camera3D

func _ready():
	GraphicManager.on_setResolution.append(Callable(self, "resetViewportSize"))
	resetViewportSize()
	
func resetViewportSize():
	subViewport.size.x = GraphicManager.resolution.x
	subViewport.size.y = GraphicManager.resolution.y

func getProjectedVector2(Rvector3:Vector3)->Vector2:
	return camera.unproject_position(Rvector3)
