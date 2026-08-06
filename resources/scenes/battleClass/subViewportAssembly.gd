extends SubViewportContainer
class_name subViewportAssembly
@export var subViewport:SubViewport
@export var camera:Camera3D
#@export var currentFloor:floorClass
#@export var currentCorridor:corridorClass
@export var currentLayer:layerClass
var manager:battleManager
var targetPosition:Vector3

func _ready():
	GraphicManager.on_setResolution.append(Callable(self, "resetViewportSize"))
	resetViewportSize()
	targetPosition = camera.position
	
func setManager(Rmaneger:battleManager):
	manager = Rmaneger
	
func moveCamera(Rlayer:layerClass):
	print("cameramoved")
	camera.rotation_degrees = Rlayer.corridor.orient
	var newbasis:Basis = Basis.from_euler(Rlayer.corridor.orient * PI / 180.0)
	var front:Vector3 = -newbasis.z
	
	#camera.set_position(Rlayer.position + front * -20) ##이부분을 목표vector3로 대체하고 process에서 목적지점까지 부드럽게 움직이게하기
	targetPosition = Rlayer.position + front * -20
	
	currentLayer = Rlayer
	print(Rlayer.layerNum)
	print(Rlayer.position + front * -20)
	
func moveCameraForward(): 
	if (currentLayer.corridor.layers.size() - 1 >= currentLayer.layerNum + 1):
		moveCamera(currentLayer.corridor.layers[currentLayer.layerNum + 1])
	else: print("end of corridor(last)")
	
func moveCameraBackward():
	if (0 <= currentLayer.layerNum - 1):
		moveCamera(currentLayer.corridor.layers[currentLayer.layerNum - 1])
	else: print("end of corridor(first)")

func initialize():
	manager.inputManager.subscribeInput("action_field_scroll_up", Callable(self, "moveCameraForward"), inputManager.DETECTTYPE.PRESSED)
	manager.inputManager.subscribeInput("action_field_scroll_down", Callable(self, "moveCameraBackward"), inputManager.DETECTTYPE.PRESSED)

func resetViewportSize():
	subViewport.size.x = GraphicManager.resolution.x
	subViewport.size.y = GraphicManager.resolution.y

func getProjectedVector2(Rvector3:Vector3)->Vector2:
	return camera.unproject_position(Rvector3)

func _process(delta):
	if (targetPosition != camera.position):
		var distance:Vector3 = targetPosition - camera.position
		var newPos:Vector3 = camera.position + 0.7 * distance 
		camera.set_position(newPos)
		print(camera.position)
