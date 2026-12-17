extends Control
class_name actionMenuClass

@onready var attack:Button = $"%attack"
@onready var move:Button = $"%move"
@onready var raycaster:Node3D = $"%raycaster"





"""
@export var manager:battleManager
@export var battle:battleClass
@export var interface:battleInterface
@export var subjectVojnik:vojnikClass
var actionTriggered:bool = false 
var viewportAssembly:subViewportAssembly

func initialize():
	viewportAssembly = battle.viewportAssembly
	var camera:Camera3D  = battle.viewportAssembly.camera
	var unprojectedPos:Vector2 = camera.unproject_position(subjectVojnik.global_position) 
	
	#너무귀찮아서 재구성 안하고 그냥 복붙함. 나중에 재구성 해야댐
	 # 카메라 뒤에 있으면 좌표를 화면 반대편으로 뒤집기
	var cam_transform = camera.global_transform
	var to_target = subjectVojnik.global_position - cam_transform.origin
	var offset:Vector2 = Vector2(0, -100)
	if cam_transform.basis.z.dot(to_target) > 0:
		# 카메라 뒤쪽 → 화면 중심 기준으로 반전
		var viewport_size = get_viewport().get_visible_rect().size
		unprojectedPos = viewport_size - unprojectedPos

	unprojectedPos += offset

	# 화면 경계 안으로 클램프 (메뉴 크기 고려)
	var half = self.size / 2.0
	var bounds = interface.fieldInterfaceContainer.get_global_rect()
	unprojectedPos.x = clamp(unprojectedPos.x, bounds.position.x + half.x, bounds.end.x - half.x)
	unprojectedPos.y = clamp(unprojectedPos.y, bounds.position.y + half.y, bounds.end.y - half.y)

	self.position = unprojectedPos - self.size / 2.0
	
	#set_position(unprojectedPos)
	
	viewportAssembly.setFocusVojnik(subjectVojnik)
	
	
func activateVojnikArea3DbyFaction(Rrange:float, dir:bool, Rfaction:factionClass)->void:
	##나중에 junction이있으면각도에따라거길통해서도재귀되게해야함(직각이면못쏘게)
	subjectVojnik.layer.Layer_activateVojnikArea3DbyFaction(Rrange, dir, Rfaction)
func deactivateVojnikArea3DbyFaction(Rrange:float, dir:bool, Rfaction:factionClass)->void:
	##나중에 junction이있으면각도에따라거길통해서도재귀되게해야함(직각이면못쏘게)
	subjectVojnik.layer.Layer_deactivateVojnikArea3DbyFaction(Rrange, dir, Rfaction)

func activateCoverArea3D(Rrange:float, dir:bool)->void:
	##나중에 junction이있으면각도에따라거길통해서도재귀되게해야함(직각이면못쏘게)
	subjectVojnik.layer.Layer_activateCoverArea3D(Rrange, dir)
func deactivateCoverArea3D(Rrange:float, dir:bool)->void:
	##나중에 junction이있으면각도에따라거길통해서도재귀되게해야함(직각이면못쏘게)
	subjectVojnik.layer.Layer_deactivateCoverArea3D(Rrange, dir)

func freeSelf(): ##대상에 대해 attack돼서 끝날 때는 안쓰고 포커스가 안옮겨가는 attack 취소나 move때만 씀
	viewportAssembly.nullFocusVojnik()
	call_deferred("queue_free")

func _input(event: InputEvent)->void: ##너무구찬아서그냥복붙함나중에리팩토링필요
	if (actionTriggered == true): return
	if Input.is_action_just_pressed("key_LMB"):
		if not get_global_rect().has_point(get_viewport().get_mouse_position()):
			freeSelf()

func mouseRaycast()->Dictionary: ##raycast의 result 그대로 반환
	self.visible = false
	await get_tree().process_frame ##왜인진 모르겠지만 process_frame이 두번 있어야 안 씹힘
	while true:
		await get_tree().process_frame
		if (Input.is_action_just_pressed("key_LMB")):
			break;
	var pos:Vector2 = get_viewport().get_mouse_position()
	
	#####요 아래로는 급해서 ai쓴거라 이해 및 리팩토링 필수
	
	var space_state:PhysicsDirectSpaceState3D = raycaster.get_world_3d().direct_space_state
	
	# 광선의 시작점(카메라 위치)과 끝점(뷰포트 위치 기준) 계산
	var origin:Vector3 = battle.viewportAssembly.camera.project_ray_origin(pos)
	var end:Vector3 = origin + battle.viewportAssembly.camera.project_ray_normal(pos) * 1000
	##단위가 얼만지 모름. 시작점, 끝나는점 부분인데, 만약 단위가 position의 값 같은 m면 *1000은 너무 멀어서 불필요하게 멀리까지 캐스팅할듯 나중에 적절히 수정<-레이어 하나당 거리가 일단 평균 10정도로 해놨는데 100레이어인가
	##한 10레이어 정도 거리인듯?
	##나중에는 사거리(공사,이사)받아서 거기까지만 하게 해도 될듯
	
	var dir:Vector3 = Vector3(end - origin).normalized()
	var shiftedOrigin:Vector3 = origin + dir * 15
	#var shiftedOrigin:Vector3 = origin

	# 물리 질의(Query) 파라미터 생성
	var query:PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(shiftedOrigin, end)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	
	# 레이캐스트 실행
	var result:Dictionary = space_state.intersect_ray(query)
	if (result.has("normal")):
		if (dir.dot(result.normal) > 0):
			result["MYdir"] = battle.viewportAssembly.isCameraDirectionFlipped
		else: result["MYdir"] = !battle.viewportAssembly.isCameraDirectionFlipped
		#result["MYdir"] = dir.dot(result.normal)
	self.visible = true
	return result

func _on_attack_button_down() -> void:
	actionTriggered = true
	attack.disabled = true
	attack.visible = false
	print("debug attack entered")
	##interface.redAll()
	##await 
	##await get_tree().create_timer(0.01).timeout
	
	for i in subjectVojnik.faction.hostile:
		activateVojnikArea3DbyFaction(subjectVojnik.weapon.maxRange, 0, i)
		activateVojnikArea3DbyFaction(subjectVojnik.weapon.maxRange, 1, i)
	var result:Dictionary = await mouseRaycast()
	for i in subjectVojnik.faction.hostile:
		deactivateVojnikArea3DbyFaction(subjectVojnik.weapon.maxRange, 0, i)
		deactivateVojnikArea3DbyFaction(subjectVojnik.weapon.maxRange, 1, i)
	if result:
		print("충돌한 객체: ", result.collider)
		print("충돌 지점: ", result.position)
		if (result.collider.visual is visualVojnikClass):
			##여기부턴내코드
			manager.order_attack(subjectVojnik, result.collider.visual.actual) ##아직아님
		elif (result.collider.visual is visualCoverClass):
			if (result.collider.visual.actual.vojnik != null):
				manager.order_attack(subjectVojnik, result.collider.visual.actual.vojnik)
		call_deferred("queue_free")
	else: freeSelf()


func _on_move_button_down() -> void:
	actionTriggered = true
	move.disabled = true
	move.visible = false
	
	activateCoverArea3D(30, 0) ##임시로 30인데, 남은 행동력에 따라 되게 해야 함
	activateCoverArea3D(30, 1)
	var result:Dictionary = await mouseRaycast()
	deactivateCoverArea3D(30, 0)
	deactivateCoverArea3D(30, 1)
	
	if result:
		print("충돌한 객체: ", result.collider)
		print("충돌 지점: ", result.position)
		if (result.collider.visual is visualCoverClass):
			##여기부턴내코드
			#manager.order_move(subjectVojnik, result.collider.visual.actual) ##아직아님
			#manager.order_move(subjectVojnik, result) ##MYdir도 같이 보내기
			manager.order_move(subjectVojnik, result.collider.visual.actual, result.MYdir)
			
	freeSelf()
"""
