extends SubViewportContainer
class_name subViewportAssembly

@onready var subViewport:SubViewport = $"%subViewport"
@onready var camera:Camera3D = $"%camera"
var layerCursor:layerClass
const COVERMASK:int = 1<<8
const VOJNIKMASK:int = 1<<9
const SIDEDOT:float = 0.2 ##앞뒤로 이만큼도 안 가면 옆으로 난 갈래
const SIDEAIM:float = 0.35 ##커서가 가운데에서 이만큼 벗어나야 옆을 가리킨 것. 화면 끝이 1
const SAMESPOT:float = 40 ##커서가 이만큼 안 움직였으면 가만히 둔 것
var steps:Array[Dictionary] ##휠로 지나온 길. {from, front, to, view, back, mouse}. 휠이 아닌 것으로 옮기면 비움
var heading:Vector3 = Vector3.ZERO ##옆 통로로 꺾기 전에 보던 쪽. 나올 때 그쪽을 봄
signal S_vojnikClicked(Rvojnik:vojnikClass)
signal S_coverClicked(Rcover:coverClass)
signal S_nothingClicked

func setCursor(Rl:layerClass, Rwish:Vector3 = Vector3.ZERO)->void:
	steps.clear()
	layerCursor = Rl
	var before:Vector3 = -camera.originalBasis.z
	var isFirst:bool = camera.edge.is_empty()
	camera.travel(Rl)
	camera.setOrientation(Rl.basis, Rwish)
	if isFirst: ##전투를 시작할 때는 이미 그쪽을 보고 있음
		camera.yaw = camera.getYawOf(camera.originalBasis)
	if absf(before.dot(-camera.originalBasis.z)) < 0.5 and not isFirst:
		heading = before
	faceCameraClass.watching = Rl

func waitStill()->void: ##카메라가 도착할 때까지 기다림
	while camera.isMoving():
		await get_tree().process_frame

func isCovered()->bool: ##멈춤 창이나 컷신이 떠 있나
	var interface:battleInterface = get_parent()
	return interface.battlePauseMenu.visible or interface.cutScenes.values().any(func(i): return is_instance_valid(i) and i.visible)

func _input(event):
	if isCovered(): ##뒤에서 휠과 우클릭이 먹지 않게
		return
	var forward:bool = event.is_action_pressed("key_MW_up")
	var backward:bool = event.is_action_pressed("key_MW_down")
	if forward or backward:
		if retrace(backward):
			return
		var tgt:layerClass = raycast(backward)
		if tgt != null:
			var step:Dictionary = {"from": layerCursor, "front": -camera.originalBasis.z, "to": tgt, "back": backward, "mouse": get_local_mouse_position()}
			var past:Array[Dictionary] = steps.duplicate()
			setCursor(tgt, getWish(tgt, backward))
			step.view = -camera.originalBasis.z
			steps.assign(past + [step])
	if event.is_action_pressed("action_flip_camera"):
		camera.flip()
		
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		click(event.position)

func click(Rpos:Vector2)->void:
	var hit:Node = getThingAt(Rpos)
	if hit is vojnikClass:
		S_vojnikClicked.emit(hit)
	elif hit is coverClass:
		S_coverClicked.emit(hit)
	else:
		S_nothingClicked.emit()

func getThingAt(Rpos:Vector2)->Node: ##보이는 것이 그대로 잡힘. 가까운 것부터 보고, 그림이 비어 있는 곳은 지나침
	var hits:Array[Dictionary] = pickAll(Rpos)
	var hit:Node = null if hits.is_empty() else hits[0].node ##그림 바로 옆을 누르면 가까운 것으로 봐줌
	for i in hits: ##그림이 있는 곳을 정확히 누름
		if isDrawnAt(i.node, i.position):
			hit = i.node
			break
	if hit is coverClass and hit.slot != null: ##누가 앉은 엄폐물을 누르면 그 병력을 누른 것으로
		hit = hit.slot
	return hit

func pickAll(Rpos:Vector2)->Array[Dictionary]: ##누른 곳에 겹친 병력과 엄폐물. 가까운 것부터 {node, position}. 벽에 가린 것은 뺌
	var found:Array[Dictionary] = []
	var from:Vector3 = camera.project_position(Rpos, camera.near)
	var query:PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, camera.project_position(Rpos, camera.far), COVERMASK | VOJNIKMASK)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var passed:Array[RID] = []
	while true:
		query.exclude = passed
		var result:Dictionary = camera.get_world_3d().direct_space_state.intersect_ray(query)
		if result.is_empty():
			return found
		passed.append(result.rid)
		var node:Node = result.collider
		while node != null and not (node is vojnikClass or node is coverClass):
			node = node.get_parent()
		if get_tree().get_nodes_in_group("G_Wall").any(func(w): return w.hides(from, result.position)): ##그 뒤의 것도 모두 가림
			return found
		if node != null and node.visual.visible:
			found.append({"node": node, "position": result.position})
	return found

static var pictures:Dictionary[Texture2D, Image] ##그림의 투명한 곳을 알아보려고 한 번 읽어 둔 것

func isDrawnAt(Rnode:Node3D, Rposition:Vector3)->bool: ##그 자리에 그림이 그려져 있나
	var sprites:Array[Sprite3D] = []
	if Rnode is coverClass:
		sprites.assign([Rnode.visual.spriteBack, Rnode.visual.spriteFront])
	else:
		sprites.assign([Rnode.visual.back, Rnode.visual.front])
	for i in sprites:
		if i.global_basis.z.dot(camera.global_basis.z) <= 0: ##지금 안 보이는 면
			continue
		if not pictures.has(i.texture):
			var image:Image = i.texture.get_image()
			if image.is_compressed():
				image.decompress()
			pictures[i.texture] = image
		var picture:Image = pictures[i.texture]
		var local:Vector3 = i.to_local(Rposition)
		if i.flip_h: ##오른쪽을 보는 옆모습
			local.x *= -1
		var pixel:Vector2i = Vector2i(roundi(picture.get_width() / 2.0 + local.x / i.pixel_size - i.offset.x), roundi(picture.get_height() / 2.0 - local.y / i.pixel_size + i.offset.y))
		if Rect2i(Vector2i.ZERO, picture.get_size()).has_point(pixel) and picture.get_pixelv(pixel).a > 0.3:
			return true
	return false

##커서를 가만히 두고 휠을 반대로 돌리면 온 길을 그대로 되짚음
func retrace(Rback:bool)->bool:
	if steps.is_empty():
		return false
	var past:Array[Dictionary] = steps.duplicate()
	var last:Dictionary = past.pop_back()
	if last.back == Rback:
		return false
	if last.view.dot(-camera.originalBasis.z) < 0.9 or last.mouse.distance_to(get_local_mouse_position()) > SAMESPOT: ##뒤돌았거나 커서를 옮김
		steps.clear()
		return false
	setCursor(last.from, last.front)
	steps.assign(past)
	return true

func getAim()->float: ##커서가 화면의 왼쪽 끝이면 -1, 오른쪽 끝이면 1. 가운데 언저리는 0
	var aim:float = clampf(get_local_mouse_position().x / size.x * 2 - 1, -1, 1)
	return aim if absf(aim) > SIDEAIM else 0.0

##옮겨 간 자리에서 볼 쪽. 앞이든 뒤든 커서 쪽을 봄
func getWish(Rto:layerClass, Rback:bool)->Vector3:
	var way:Vector3 = Rto.position - layerCursor.position
	way.y = 0
	var wish:Vector3 = -way.normalized() if Rback else way.normalized()
	if getAim() == 0:
		return wish + heading * 0.7
	return wish + camera.originalBasis.x * signf(getAim())

##휠로 갈 수 있는 이웃. 앞으로는 앞쪽만, 뒤로는 뒤쪽만. 옆 갈래는 커서가 그쪽(뒤로 갈 때는 반대쪽)에 있을 때만
func getChoices(Rback:bool)->Array[layerClass]:
	return layerCursor.junctions.filter(func(i):
		var way:Vector3 = i.position - layerCursor.position
		way.y = 0
		way = way.normalized()
		if Rback: ##커서를 보면서 물러나므로 모두 반대
			way = -way
		var ahead:float = way.dot(-camera.originalBasis.z)
		return ahead > SIDEDOT or (ahead > -SIDEDOT and way.dot(camera.originalBasis.x) * getAim() > 0))

func raycast(reverse:bool)->Node:
	var junctions:Array[layerClass] = getChoices(reverse)
	if junctions.is_empty():
		return null
	var rayLength:float = 0
	for i in junctions:
		var len:float = (i.position - camera.getGoal().origin).length()
		if rayLength < len:
			rayLength = len
		i.enableArea()
	rayLength += 20
	var mousePos:Vector2 = get_local_mouse_position() ##화면을 올려 놓아도 맞게
	var toGoal:Transform3D = camera.getGoal() * camera.transform.affine_inverse() ##휠을 빨리 돌려도 카메라가 도착할 자리와 방향에서 고름
	var origin:Vector3 = toGoal * camera.project_ray_origin(mousePos)
	var projtemp:Vector3 = toGoal.basis * camera.project_ray_normal(mousePos)
	origin += projtemp*camera.STEPBACK.length()
	if reverse: ##커서를 반대로 봄. 왼쪽을 가리키면 오른쪽 뒤로
		var away:Vector3 = origin - layerCursor.position
		origin -= 2 * Vector3(away.x, 0, away.z)
		projtemp *= Vector3(-1, 1, -1)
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
