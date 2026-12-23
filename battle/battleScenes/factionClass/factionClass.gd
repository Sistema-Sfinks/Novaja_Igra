extends Node
class_name factionClass

@export var factionName:String
@export var hostile:Array[factionClass]
@export var friendly:Array[factionClass]
@export var shootLimits:Array[int] = [1, 2, 2, 3, 3, 3] ##턴마다 최대 몇 명이 겨누나. 넘으면 마지막 값
var vojniks:Array[vojnikClass]
var waiting:Array[vojnikClass] ##아직 등장 안 한 병력
var escapedCount:int = 0

func _ready()->void:
	var childs:Array[Node] = get_children()
	for i in childs:
		if i is vojnikClass:
			if i.spawnTurn != 1:
				waiting.append(i)
				i.hideAway()
			else:
				vojniks.append(i)
			

func isPlayer()->bool:
	return get_tree().current_scene.manager.playerFaction == self

func checkEmpty()->bool:
	return vojniks.is_empty() and waiting.all(func(i): return i.spawnTurn == 0) ##올 때가 정해진 병력이 남았으면 전멸이 아님

func initializeVojniks()->void:
	for i in vojniks:
		i.settle(i.cover)

func startTurn()->void:
	for i in vojniks:
		i.startTurn()

func spawnFor(Rturn:int)->void:
	for i in waiting.duplicate():
		if i.spawnTurn == 0 or i.spawnTurn > Rturn:
			continue
		var spot:coverClass = i.cover if i.cover.slot == null else i.getLayer().getEmptyCover()
		if spot == null: ##자리가 없으면 다음 턴에 다시
			continue
		waiting.erase(i)
		vojniks.append(i)
		i.visible = true
		i.settle(spot)

func planTurn(Rturn:int)->void: ##지휘관. 몇 명이 겨눌지는 표가, 누가 겨눌지는 거리가 정함
	var limit:int = shootLimits[mini(Rturn, shootLimits.size()) - 1]
	var shooters:Array[vojnikClass] = []
	var thrower:vojnikClass = null ##한 턴에 한 명만 던짐
	for i in vojniks:
		if i.role == vojnikClass.roles.RUNNER and i.getLayer().get_parent().enemyExit != null:
			i.setPlan(vojnikClass.plans.ESCAPE)
		elif i.role == vojnikClass.roles.GRENADIER and i.grenades > 0 and thrower == null and i.getThrowLayer() != null:
			thrower = i
			i.setPlan(vojnikClass.plans.THROW)
		elif not i.getTargets().is_empty():
			shooters.append(i)
		elif i.holds:
			i.setPlan(vojnikClass.plans.HOLD)
		elif i.getNearestFoe() != null:
			i.setPlan(vojnikClass.plans.ADVANCE)
	shooters.sort_custom(func(a, b): return a.distanceTo(a.getNearestFoe()) < b.distanceTo(b.getNearestFoe()))
	for i in shooters.size():
		shooters[i].setPlan(vojnikClass.plans.AIM if i < limit else vojnikClass.plans.HOLD)

func runTurn()->void:
	for i in vojniks.duplicate(): ##도는 중에 도주한 병력이 빠지므로 복사본으로
		if is_instance_valid(i):
			await i.runPlan()


"""

##팩션 고유 특성도 나중에 추가


##얘를 지휘관AI처박는 클래스로 쓸거임

		

func removeVojnik(Rvojnik:vojnikClass)->void:
	if (vojniks.has(Rvojnik) == true):
		vojniks.erase(Rvojnik)

func setPlayer(isP:bool)->void:
	isPlayer = isP

func regenAp()->void:
	for i in vojniks:
		i.regenAp()

func gainTurn()->void:
	regenAp()
	if (isPlayer): return
	if vojniks.size() <= 0: 
		endTurn()
		return
	##적ai코드?
	var arr:Array[vojnikClass]
	for i in vojniks:
		arr = i.seekTarget()
		if arr.is_empty():
			manager.order_move(i, i.corridor.layers[i.layer.layerNum - 1].covers[0], -1) ##임시
		else: manager.order_attack(i, arr[0])
		await get_tree().create_timer(0.3).timeout
	
	
	##
	endTurn()
	
func endTurn()->void:
	manager.rollTurn()

func unload()->void:
	call_deferred("queue_free")
"""
