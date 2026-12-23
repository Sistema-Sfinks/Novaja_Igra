extends Node
class_name supportClass ##BTR 기관포 지원. 배치도에서 고른 레이어를 다음 내 차례가 시작될 때 쓸어버림

const COOLDOWN:int = 2 ##쏜 뒤 이만큼의 차례가 지나야 다시 부름
const DELAYED:bool = true ##끄면 고르자마자 쏨
const SHELLS:int = 10
const SHELLGAP:float = 0.07

signal S_fired(Rlayer:layerClass)

var manager:battleManager
var available:bool = false ##지원이 도착했나. event_enableSupport가 켬
var aiming:bool = false ##배치도에서 고르는 중
var target:layerClass = null ##쏘기로 한 곳
var coolLeft:int = 0

func setup(Rmanager:battleManager)->void:
	manager = Rmanager
	available = false
	aiming = false
	target = null
	coolLeft = 0

func isReady()->bool:
	return available and coolLeft == 0 and target == null

func toggleAim()->void: ##단추가 부름. 한 번 더 누르면 취소
	if manager.isLocked() or not isReady():
		return
	aiming = not aiming

func choose(Rlayer:layerClass)->bool: ##배치도가 부름. 고르는 중이 아니면 false
	if not aiming or manager.isLocked():
		return false
	aiming = false
	target = Rlayer
	if not DELAYED:
		fireNow()
	return true

func fireNow()->void:
	manager.busy = true
	await fire()
	if manager.pack == null: ##쏘는 도중에 전투가 끝남
		return
	manager.busy = false
	manager.refreshTints()

func startTurn()->void: ##내 차례가 시작될 때. 예고를 정하기 전에 불러야 죽은 적이 예고에 안 낌
	coolLeft = maxi(coolLeft - 1, 0)
	if target != null:
		await fire()

func fire()->void: ##지정한 레이어의 모두. 우리 편도 맞음
	var spot:layerClass = target
	target = null
	coolLeft = COOLDOWN
	S_fired.emit(spot)
	for i in SHELLS:
		var from:Vector3 = spot.global_position + spot.global_basis * Vector3(Global.Random.randf_range(-3, 3), 4, 30)
		var to:Vector3 = spot.global_position + spot.global_basis * Vector3(Global.Random.randf_range(-7, 7), Global.Random.randf_range(-5, 0), Global.Random.randf_range(-3, 3))
		hitEffectClass.shell(spot, from, to)
		await get_tree().create_timer(SHELLGAP).timeout
		if manager.pack == null:
			return
	for i in spot.covers:
		if i.slot != null:
			i.slot.takeHit(i.slot.hp)
