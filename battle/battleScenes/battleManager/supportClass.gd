extends Node
class_name supportClass ##BTR 기관포 지원. 배치도에서 고른 창가 레이어를 내 차례가 끝날 때 쓸어버림

const COOLDOWN:int = 2 ##쏜 뒤 이만큼의 차례를 쉼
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
	return available and coolLeft == 0

func toggleAim()->void: ##단추가 부름. 이미 골랐으면 다시 고름, 고르는 중이면 취소
	if manager.isLocked() or not isReady():
		return
	aiming = not aiming
	target = null

func choose(Rlayer:layerClass)->bool: ##배치도가 부름. 고르는 중이 아니면 false
	if not aiming or manager.isLocked():
		return false
	if not Rlayer.hasWindow(): ##벽에 막혀 못 쏨. 계속 고르는 중
		manager.get_parent().interface.hud.say("창이 없는 칸은 사격할 수 없다", 2.5)
		return true
	aiming = false
	target = Rlayer
	return true

func startTurn()->void: ##내 차례가 시작될 때
	coolLeft = maxi(coolLeft - 1, 0)

func endTurn()->void: ##내 차례가 끝날 때. 적이 움직이기 전이라 거기 있던 적은 아무것도 못 함
	aiming = false
	if target != null:
		await fire()

func fire()->void: ##지정한 레이어의 모두. 우리 편도 맞음
	var spot:layerClass = target
	target = null
	coolLeft = COOLDOWN + 1 ##바로 다음 startTurn에서 하나 줄어드므로
	S_fired.emit(spot)
	await manager.focus(spot, null, 0.25)
	if manager.pack == null:
		return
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
