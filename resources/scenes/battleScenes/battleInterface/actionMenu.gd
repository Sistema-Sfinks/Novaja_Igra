extends Control
class_name actionMenu

@export var attack:Button
@export var move:Button
@export var raycaster:Node3D
@export var manager:battleManager
@export var battle:battleClass
@export var interface:battleInterface
@export var subjectVojnik:vojnikClass

func _ready():
	pass

func _on_attack_button_down():
	##interface.redAll()
	##await 
	await get_tree().create_timer(0.1).timeout
	while true:
		await get_tree().process_frame
		if (Input.is_action_just_pressed("key_LMB")):
			break;
	var pos:Vector2 = get_viewport().get_mouse_position()
	
	#####요 아래로는 급해서 ai쓴거라 이해 및 리팩토링 필수
	
	var space_state = raycaster.get_world_3d().direct_space_state
	
	# 광선의 시작점(카메라 위치)과 끝점(뷰포트 위치 기준) 계산
	var origin = battle.viewportAssembly.camera.project_ray_origin(pos)
	var end = origin + battle.viewportAssembly.camera.project_ray_normal(pos) * 1000
	
	# 물리 질의(Query) 파라미터 생성
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = true
	
	# 레이캐스트 실행
	var result = space_state.intersect_ray(query)
	
	if result:
		print("충돌한 객체: ", result.collider)
		print("충돌 지점: ", result.position)
	
	
	
	
	if (result.collider.asdf is visualVojnikClass):
		##여기부턴내코드
		manager.order_attack(subjectVojnik, result.collider.asdf.vojnik) ##아직아님
	
	call_deferred("queue_free")
