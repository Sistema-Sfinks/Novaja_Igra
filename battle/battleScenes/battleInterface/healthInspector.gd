extends Control
class_name healthInspectorClass



"""
@export var Myvojnik:vojnikClass
@export var headBar:ProgressBar
@export var thoraxBar:ProgressBar
@export var stomachBar:ProgressBar
@export var armRBar:ProgressBar
@export var armLBar:ProgressBar
@export var legRBar:ProgressBar
@export var legLBar:ProgressBar
var battle:battleClass
var interface:battleInterface

func setVojnik(Rvojnik:vojnikClass)->void:
	Myvojnik = Rvojnik

func adjustMaxPart()->void:
	headBar.max_value = Myvojnik.hp.maxPart["head"]
	thoraxBar.max_value = Myvojnik.hp.maxPart["thorax"]
	stomachBar.max_value = Myvojnik.hp.maxPart["stomach"]
	armRBar.max_value = Myvojnik.hp.maxPart["armR"]
	armLBar.max_value = Myvojnik.hp.maxPart["armL"]
	legRBar.max_value = Myvojnik.hp.maxPart["legR"]
	legLBar.max_value = Myvojnik.hp.maxPart["legL"]
	
func adjustPart()->void: ##Myvojnik의 체력 관련에 구독해놓을거임
	headBar.value = Myvojnik.hp.part["head"]
	thoraxBar.value = Myvojnik.hp.part["thorax"]
	stomachBar.value = Myvojnik.hp.part["stomach"]
	armRBar.value = Myvojnik.hp.part["armR"]
	armLBar.value = Myvojnik.hp.part["armL"]
	legRBar.value = Myvojnik.hp.part["legR"]
	legLBar.value = Myvojnik.hp.part["legL"]

func initialize()->void:
	adjustMaxPart()
	adjustPart()
	Myvojnik.hp.on_after_damagePart.append(Callable(self, "adjustPart"))

	#####
	##이하로는 actionmenu에서 그냥 가져온거기 때문에 나중에 거기 부분은 분리해서 여기 상속시켜야함
	#####
	var camera:Camera3D = battle.viewportAssembly.camera
	var unprojectedPos:Vector2 = camera.unproject_position(Myvojnik.global_position) 
	
	#너무귀찮아서 재구성 안하고 그냥 복붙함. 나중에 재구성 해야댐
	 # 카메라 뒤에 있으면 좌표를 화면 반대편으로 뒤집기
	var cam_transform = camera.global_transform
	var to_target = Myvojnik.global_position - cam_transform.origin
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

func removeSelf()->void:
	Myvojnik.hp.on_after_damagePart.erase(Callable(self, "adjustPart"))
	call_deferred("queue_free")
"""
