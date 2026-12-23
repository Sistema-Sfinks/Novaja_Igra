extends SubViewportContainer
class_name subViewportAssembly

@onready var subViewport:SubViewport = $"%subViewport"
@onready var camera:Camera3D = $"%camera"
var layerCursor:layerClass
const COVERMASK:int = 1<<8
const VOJNIKMASK:int = 1<<9
signal S_vojnikClicked(Rvojnik:vojnikClass)
signal S_coverClicked(Rcover:coverClass)
signal S_nothingClicked

func setCursor(Rl:layerClass, Rwish:Vector3 = Vector3.ZERO)->void:
	layerCursor = Rl
	camera.setReceivedPosition(Rl.position)
	camera.setOrientation(Rl.basis, Rwish)

func _input(event):
	var forward:bool = event.is_action_pressed("key_MW_up")
	var backward:bool = event.is_action_pressed("key_MW_down")
	if forward or backward:
		#var degree:float = camera.getZXMouseDegree()
		#if backward:
		#	degree += 180
		#var tgt:layerClass = layerCursor.getJunctionWith(degree)
		var tgt:layerClass
		if backward:
			tgt = raycast(true)
		else: tgt = raycast(false)
		if tgt != null:
			if backward == false:
				if abs(Utils.getZXDegree(camera, tgt, camera.basis * camera.STEPBACK)) <= 90:
					setCursor(tgt, tgt.position - layerCursor.position) ##옛: setCursor(tgt)
			else:
				if abs(Utils.getZXDegree(camera, tgt, camera.basis * camera.STEPBACK)) > 90:
					setCursor(tgt, layerCursor.position - tgt.position) ##옛: setCursor(tgt)
	if event.is_action_pressed("action_flip_camera"):
		camera.flip()
		
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		click(event.position)

func click(Rpos:Vector2)->void:
	var hit:Node = pick(Rpos, VOJNIKMASK)
	if hit == null:
		hit = pick(Rpos, COVERMASK)
	if hit is coverClass and hit.slot != null: ##누가 앉은 엄폐물을 누르면 그 병력을 누른 것으로
		hit = hit.slot
	if hit is vojnikClass:
		S_vojnikClicked.emit(hit)
	elif hit is coverClass:
		S_coverClicked.emit(hit)
	else:
		S_nothingClicked.emit()

func pick(Rpos:Vector2, Rmask:int)->Node:
	var from:Vector3 = camera.project_position(Rpos, camera.near)
	var to:Vector3 = camera.project_position(Rpos, camera.far)
	var query:PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, Rmask)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var result:Dictionary = camera.get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return null
	var node:Node = result.collider
	while node != null and not (node is vojnikClass or node is coverClass):
		node = node.get_parent()
	return node

func raycast(reverse:bool)->Node:
	var junctions:Array[layerClass] = layerCursor.junctions
	if junctions.is_empty():
		return null
	var rayLength:float = 0
	for i in junctions:
		var len:float = (i.position - camera.position).length()
		if rayLength < len:
			rayLength = len
		i.enableArea()
	rayLength += 20
	var mousePos:Vector2 = get_local_mouse_position() ##화면을 올려 놓아도 맞게
	var origin:Vector3 = camera.project_ray_origin(mousePos)
	var projtemp:Vector3 = camera.project_ray_normal(mousePos)
	if reverse: projtemp *= -1
	origin += projtemp*camera.STEPBACK.length()
	var destination:Vector3 = origin + projtemp * rayLength
	
	var rayQuery:PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, destination,1<<7)
	rayQuery.collide_with_areas = true
	rayQuery.collide_with_bodies = false
	var spaceState:PhysicsDirectSpaceState3D = camera.get_world_3d().direct_space_state
	var result:Dictionary = spaceState.intersect_ray(rayQuery)
	if not result.is_empty() and result.collider.get_parent() is layerClass:
		for i in junctions:
			i.disableArea()
		return result.collider.get_parent()
		
	######ai
	var nearest_area: Area3D = null
	var min_dist_sq := INF

	for i in junctions:
		if not is_instance_valid(i.area):
			continue

		var closest_pt := Geometry3D.get_closest_point_to_segment(i.area.global_position, origin, destination)
		var dist_sq := i.area.global_position.distance_squared_to(closest_pt)

		if dist_sq < min_dist_sq:
			min_dist_sq = dist_sq
			nearest_area = i.area
	for i in junctions:
		i.disableArea()
	return nearest_area.get_parent()
	######



"""
#@export var currentFloor:floorClass
#@export var currentCorridor:corridorClass
@export var currentLayer:layerClass
@export var isCameraDirectionFlipped:bool = false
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
	
func flipDirection() -> void:
	setCameraDirectionFlipped(not isCameraDirectionFlipped)

func setDirectionForward() -> void:
	setCameraDirectionFlipped(false)

func setDirectionBackward() -> void:
	setCameraDirectionFlipped(true)

func setCameraDirectionFlipped(flipped: bool) -> void:
	isCameraDirectionFlipped = flipped
	moveCamera(currentLayer)
	_updateAllVojnikCoverSorting()

func _updateAllVojnikCoverSorting() -> void:
	if not is_instance_valid(manager):
		return
	for vojnik in manager.vojniks:
		##if is_instance_valid(vojnik) and is_instance_valid(vojnik.visual):
		vojnik.visual.update_cover_sorting()

func adjustDirection(Rlayer: layerClass) -> void:
	camera.rotation_degrees = Rlayer.corridor.orient + (Vector3(0, 180, 0) if isCameraDirectionFlipped else Vector3.ZERO)

func setManager(Rmaneger:battleManager)->void:
	manager = Rmaneger
	
func adjustFront(Rlayer: layerClass) -> void:
	var corridorBasis: Basis = Basis.from_euler(Rlayer.corridor.orient * PI / 180.0)
	front = corridorBasis.z if isCameraDirectionFlipped else -corridorBasis.z

func moveCamera(Rlayer: layerClass) -> void:
	# Always recompute the camera basis, even when the layer itself did not change.
	adjustDirection(Rlayer)
	adjustFront(Rlayer)
	targetPosition = Rlayer.global_position - front * 20.0
	currentLayer = Rlayer

func moveCameraForward()->void:
	if isCameraDirectionFlipped:
		moveCameraActualBackward()
	else:
		moveCameraActualForward()

func moveCameraBackward()->void:
	if isCameraDirectionFlipped:
		moveCameraActualForward()
	else:
		moveCameraActualBackward()
	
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

func _process(delta: float) -> void:
	if focusVojnik != null:
		# Blend toward the target without moving the camera through the current layer.
		var homePosition: Vector3 = currentLayer.global_position - front * 20.0
		var focusPosition: Vector3 = focusVojnik.global_position - front * 20.0 + Vector3.UP * 4.0
		var focusTarget: Vector3 = homePosition.lerp(focusPosition, 0.65)
		var depthFromLayer: float = (focusTarget - currentLayer.global_position).dot(front)
		if depthFromLayer > -2.0:
			focusTarget -= front * (depthFromLayer + 2.0)
		targetPosition = focusTarget
	elif focusJustNulled:
		moveCamera(currentLayer)
		focusJustNulled = false

	var targetFov: float = 37.0 if focusVojnik != null else 45.0
	camera.fov = lerpf(camera.fov, targetFov, delta * 5.0)

	dynamicProgress += delta
	if dynamicProgress >= DYNAMIC_INTERVAL:
		dynamicProgress = 0.0
		var nx: float = randf_range(-DYNAMIC_MAGNITUDE, DYNAMIC_MAGNITUDE)
		var ny: float = randf_range(-DYNAMIC_MAGNITUDE, DYNAMIC_MAGNITUDE)
		var nz: float = randf_range(-DYNAMIC_MAGNITUDE, DYNAMIC_MAGNITUDE)
		dynamicV3 = Vector3(nx, ny, nz)

	var prevPos: Vector3 = camera.position
	dynamicOffset = dynamicOffset.lerp(dynamicV3, 1.0 - exp(-DYNAMIC_SPEED * delta))
	var finalTarget: Vector3 = targetPosition + dynamicOffset
	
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
"""
