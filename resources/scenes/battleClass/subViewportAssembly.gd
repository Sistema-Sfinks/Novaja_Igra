extends SubViewportContainer
class_name subViewportAssembly
@export var subViewport:SubViewport
@export var camera:Camera3D
#@export var currentFloor:floorClass
#@export var currentCorridor:corridorClass
@export var currentLayer:layerClass
@export var isDirectionFlipped:bool = false
var manager:battleManager
var targetPosition:Vector3
var dynamicPosition:Vector3
var front:Vector3
var focusVojnik:vojnikClass = null
var focusJustNulled:bool = false

func _ready()->void:
	GraphicManager.on_setResolution.connect(Callable(self, "resetViewportSize"))
	resetViewportSize()
	targetPosition = camera.position
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	
func setDirectionForward():
	isDirectionFlipped = false
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	moveCamera(currentLayer)
	
func setDirectionBackward():
	isDirectionFlipped = true
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	moveCamera(currentLayer)
	
func flipDirection():
	isDirectionFlipped = !isDirectionFlipped
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	moveCamera(currentLayer)
	
func adjustDirection(Rlayer)->void:
	if (isDirectionFlipped):
		camera.rotation_degrees = Rlayer.corridor.orient + Vector3(0, 180, 0)
	else: camera.rotation_degrees = Rlayer.corridor.orient
	
func setManager(Rmaneger:battleManager)->void:
	manager = Rmaneger
	
func adjustFront(Rlayer:layerClass)->void:
	var newbasis:Basis = Basis.from_euler(Rlayer.corridor.orient * PI / 180.0)
	#var front:Vector3 if로 갈리니까 아예 전역으로뺌
	if (isDirectionFlipped): front = newbasis.z
	else: front = -newbasis.z
	
func moveCamera(Rlayer:layerClass)->void:
	print("cameramoved")
	if (currentLayer != Rlayer):
		adjustDirection(Rlayer)
		adjustFront(Rlayer)
	
	#camera.set_position(Rlayer.position + front * -20) ##이부분을 목표vector3로 대체하고 process에서 목적지점까지 부드럽게 움직이게하기
	targetPosition = Rlayer.position + front * -20
	
	currentLayer = Rlayer
	print(Rlayer.layerNum)
	print(Rlayer.position + front * -20)
	##2d영역갱신용
	#manager.interface.bakeVojniksControlAreas()
	
func moveCameraForward()->void:
	if (isDirectionFlipped):
		moveCameraActualBackward()
	else: moveCameraActualForward()

func moveCameraBackward()->void:
	if (isDirectionFlipped):
		moveCameraActualForward()
	else: moveCameraActualBackward()
	
func moveCameraActualForward()->void: 
	if (currentLayer.corridor.layers.size() - 1 >= currentLayer.layerNum + 1):
		moveCamera(currentLayer.corridor.layers[currentLayer.layerNum + 1])
	else: print("end of corridor(last)")
	
func moveCameraActualBackward()->void:
	if (0 <= currentLayer.layerNum - 1):
		moveCamera(currentLayer.corridor.layers[currentLayer.layerNum - 1])
	else: print("end of corridor(first)")

func initialize()->void:
	manager.inputManager.subscribeInput("action_field_scroll_up", Callable(self, "moveCameraForward"), inputManager.DETECTTYPE.PRESSED)
	manager.inputManager.subscribeInput("action_field_scroll_down", Callable(self, "moveCameraBackward"), inputManager.DETECTTYPE.PRESSED)
	manager.inputManager.subscribeInput("action_flip_camera", Callable(self, "flipDirection"), inputManager.DETECTTYPE.JUST_PRESSED)
	#moveCamera(currentLayer)

func resetViewportSize()->void:
	subViewport.size.x = GraphicManager.resolution.x
	subViewport.size.y = GraphicManager.resolution.y ##stretch안킨게 문제였음 해결됨->투영 크기가 이상해져서 일단 그냥 Vector2i(1152, 648)로 고정함
	#subViewport.size = Vector2i(1152, 648)

func getProjectedVector2(Rvector3:Vector3)->Vector2:
	return camera.unproject_position(Rvector3)
	
func setFocusVojnik(Rvoj:vojnikClass):
	focusVojnik = Rvoj
func nullFocusVojnik():
	focusVojnik = null
	focusJustNulled = true
func bookNullFocus(subject:vojnikClass):
	await get_tree().create_timer(1).timeout
	if (focusVojnik == subject || focusVojnik == null):
		manager.battle.viewportAssembly.nullFocusVojnik()
	
var dynamicV3:Vector3 = Vector3.ZERO
var dynamicProgress:float = 0

func _process(delta)->void:
	print("subViewport process 갱신")
	if (focusVojnik != null):
		targetPosition = focusVojnik.position + front * -18 + Vector3.UP * 4
		targetPosition+=0.3*(currentLayer.position - focusVojnik.position)
		camera.fov = 37
	else:
		if (focusJustNulled):
			moveCamera(currentLayer)
			focusJustNulled = false
			camera.fov = 45
			
	if dynamicProgress == 0:
		var nx:float = Global.Random.randf_range(0.0, 0.1)
		var ny:float = Global.Random.randf_range(0.0, 0.1)
		var nz:float = Global.Random.randf_range(0.0, 0.1)
		dynamicV3 = Vector3(nx, ny, nz)
		dynamicPosition = targetPosition + dynamicV3
	dynamicProgress += delta
	if dynamicProgress >= 1.5:
		dynamicProgress = 0

	if (dynamicPosition != camera.position):
		var distance:Vector3 = dynamicPosition - camera.position
		var newPos:Vector3 = camera.position + 0.7 * distance 
		camera.set_position(newPos)
		print(camera.position)
		manager.interface.bakeVojniksControlAreas()

func unload()->void:
	GraphicManager.on_setResolution.disconnect(Callable(self, "resetViewportSize"))
	call_deferred("queue_free")
