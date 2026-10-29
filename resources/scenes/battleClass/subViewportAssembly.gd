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
var dynamicOffset:Vector3 = Vector3.ZERO
var front:Vector3
var focusVojnik:vojnikClass = null
var focusJustNulled:bool = false
const CAMERA_SPEED:float = 45.0 #높을수록 빠르게 따라옴
const DYNAMIC_SPEED:float = 1.2
const DYNAMIC_INTERVAL:float = 1.2
const DYNAMIC_MAGNITUDE:float = 0.1
var _bake_dirty:bool = false

func _ready()->void:
	GraphicManager.on_setResolution.connect(Callable(self, "resetViewportSize"))
	resetViewportSize()
	targetPosition = camera.position
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	
func flipDirection():
	isDirectionFlipped = !isDirectionFlipped
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	moveCamera(currentLayer)
	_updateAllVojnikDirections()

func setDirectionForward():
	isDirectionFlipped = false
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	moveCamera(currentLayer)
	_updateAllVojnikDirections()

func setDirectionBackward():
	isDirectionFlipped = true
	adjustDirection(currentLayer)
	adjustFront(currentLayer)
	moveCamera(currentLayer)
	_updateAllVojnikDirections()

func _updateAllVojnikDirections():
	for vojnik in manager.vojniks:
		vojnik.setDirection(vojnik.isDirectionFlipped != isDirectionFlipped)
	
	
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
	await get_tree().create_timer(0.4).timeout
	if (focusVojnik == subject || focusVojnik == null):
		manager.battle.viewportAssembly.nullFocusVojnik()
	
var dynamicV3:Vector3 = Vector3.ZERO
var dynamicProgress:float = 0

func _process(delta)->void:
	print("subViewport process 갱신")
	if (focusVojnik != null):
		targetPosition = focusVojnik.position + front * -18 + Vector3.UP * 4
		targetPosition+=0.3*(currentLayer.position - focusVojnik.position)
		camera.fov = lerpf(camera.fov, 37.0, delta * 5.0)
	else:
		if (focusJustNulled):
			moveCamera(currentLayer)
			focusJustNulled = false
			camera.fov = lerpf(camera.fov, 45.0, delta * 5.0) ##
			
	dynamicProgress += delta
	if dynamicProgress >= DYNAMIC_INTERVAL:
		dynamicProgress = 0.0
		var nx:float = randf_range(-DYNAMIC_MAGNITUDE, DYNAMIC_MAGNITUDE)
		var ny:float = randf_range(-DYNAMIC_MAGNITUDE, DYNAMIC_MAGNITUDE)
		var nz:float = randf_range(-DYNAMIC_MAGNITUDE, DYNAMIC_MAGNITUDE)
		dynamicV3 = Vector3(nx, ny, nz)

	var prevPos:Vector3 = camera.position
	dynamicOffset = dynamicOffset.lerp(dynamicV3, 1.0 - exp(-DYNAMIC_SPEED * delta))
	var finalTarget:Vector3 = targetPosition + dynamicOffset
	camera.position = camera.position.lerp(finalTarget, 1.0 - exp(-CAMERA_SPEED * delta))

	if camera.position.distance_to(prevPos) > 0.001:
		_bake_dirty = true
		
func _physics_process(_delta:float)->void:
	if _bake_dirty:
		manager.interface.bakeVojniksControlAreas()
		_bake_dirty = false

func unload()->void:
	GraphicManager.on_setResolution.disconnect(Callable(self, "resetViewportSize"))
	call_deferred("queue_free")
