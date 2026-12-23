extends Node3D
class_name vojnikClass

@export var cover:coverClass = null ##시작 배치지점 역할도 함께 수행함


enum roles {SHOOTER, RUNNER, GUNNER} ##사격조, 도주조, 자동소총(레이어 전체를 훑음)
enum plans {HOLD, AIM, ADVANCE, ESCAPE} ##제자리, 겨눔, 다가옴, 도주
@export var role:roles = roles.SHOOTER
@export var spawnTurn:int = 1 ##몇 턴에 나타나나. 1이면 처음부터, 0이면 event_spawnVojnik이 부를 때
@export var maxHp:int = 2
@export var fireRange:int = 2 ##칸
@export var idleback:Texture2D ##이 넷은 vojnikClass.tscn에 이미 지정돼 있음
@export var idlefront:Texture2D
@export var shotback:Texture2D
@export var shotfront:Texture2D

const MOVETIME:float = 0.3
const SHOTTIME:float = 0.35
const FALLTIME:float = 0.3
const FLANKDAMAGE:int = 2
const SWEEPROUNDS:int = 4
const SWEEPGAP:float = 0.12
const TEXTSCENE:PackedScene = preload("res://battle/battleScenes/damageIndicator/damageIndicator.tscn")

const GAUGEMAX:int = 5
const GAUGESTART:int = 4
const GROWTURNS:int = 2 ##새 엄폐물에서 이만큼은 차고, 그 뒤로 깎임
const MINCHANCE:float = 0.1
const COVERDOT:float = 0.5 ##정면에서 60도 안에서 온 공격만 막음
var coverGauge:int = GAUGESTART
var stayed:int = 0 ##도착한 뒤 지난 턴

var hp:int
var plan:plans = plans.HOLD ##다음 적 턴에 할 일. 자세로 보여 줌
var lookingBack:bool = false ##레이어 앞쪽(-z)의 반대를 보나
var acted:bool = false ##이번 턴에 행동했나
var movedThisTurn:bool = false
var shotThisTurn:bool = false

@onready var faction:factionClass = get_parent()
@onready var visual:visualizer = $visualizer

func _ready()->void:
	hp = maxHp

func getLayer()->layerClass:
	return cover.getLayer()

func distanceTo(Rvojnik:vojnikClass)->int:
	return getLayer().distances.get(Rvojnik.getLayer(), 99)

func getFoes()->Array[vojnikClass]:
	var foes:Array[vojnikClass] = []
	for i in faction.hostile:
		foes.append_array(i.vojniks)
	return foes

func getNearestFoe()->vojnikClass:
	var nearest:vojnikClass = null
	for i in getFoes():
		if nearest == null or distanceTo(i) < distanceTo(nearest):
			nearest = i
	return nearest

func adjustDirection()->void: ##가장 가까운 적 쪽으로. 못 정하면 보던 쪽 그대로
	var foe:vojnikClass = getNearestFoe()
	if foe != null:
		var step:layerClass = getLayer().firstSteps.get(foe.getLayer(), getLayer())
		var toFoe:Vector3 = getLayer().position.direction_to(step.position)
		var side:float = toFoe.dot(-getLayer().basis.z)
		if absf(side) > 0.1:
			lookingBack = side < 0
	place(lookingBack)

func place(Rback:bool)->void: ##엄폐물 뒤에 세움. 뒤는 바라보는 쪽의 반대
	basis = cover.global_basis
	if Rback:
		basis.z *= -1
		basis.x *= -1
	position = cover.global_position + basis*Vector3(0,0,0.3)

func settle(Rcv:coverClass)->bool:
	if Rcv.slot != null:
		assert(false,"같은 초기 지점에 할당된 vojnik 존재") 
		return false
	if cover == null: assert(false,"초기 지점 지정 안된 vojnik 존재") 
	if cover.slot == self: ##내가 앉은 자리일 때만 비움
		cover.slot = null
	Rcv.slot = self
	cover = Rcv
	coverGauge = GAUGESTART
	stayed = 0
	adjustDirection()
	return true

func hideAway()->void: ##등장 전. 안 보이고 안 눌리는 먼 곳에 둠
	visible = false
	position = Vector3(0, -1000, 0)

func canMoveTo(Rcv:coverClass)->bool:
	return Rcv.slot == null and getLayer().distances.get(Rcv.getLayer(), 99) <= 1

func canShoot(Rtgt:vojnikClass)->bool:
	var from:layerClass = getLayer()
	var to:layerClass = Rtgt.getLayer()
	return from.distances.get(to, 99) <= fireRange and from.straights[to]

func moveTo(Rcv:coverClass)->void:
	var from:Vector3 = position
	if settle(Rcv) == false:
		return
	movedThisTurn = true
	soundClass.play("step")
	var to:Vector3 = position
	position = from
	var tween:Tween = create_tween()
	tween.tween_property(self, "position", to, MOVETIME)
	await tween.finished

func shoot(Rtgt:vojnikClass, Rhit:bool)->void:
	shotThisTurn = true
	coverGauge = maxi(coverGauge - 1, 0)
	showShot(true)
	hitEffectClass.fire(getLayer(), self, Rtgt, Rhit)
	if Rhit:
		Rtgt.takeHit(getDamageTo(Rtgt))
	else:
		Rtgt.popText("빗나감")
	await wait(SHOTTIME)
	showShot(false)

func getDamageTo(Rtgt:vojnikClass)->int: ##아군이 엄폐 안 되는 쪽(옆, 뒤, 같은 레이어)에서 쏘면 두 배. 나눠 보낼 이유
	if faction.isPlayer() and not Rtgt.isCoveredFrom(getLayer()):
		return FLANKDAMAGE
	return 1

func sweep(Rtgt:vojnikClass)->void: ##자동소총. 고른 병력의 레이어에 있는 모두에게 한 번씩
	shotThisTurn = true
	showShot(true)
	var spot:layerClass = Rtgt.getLayer()
	var victims:Array[vojnikClass] = getTargets().filter(func(i): return i.getLayer() == spot)
	for i in SWEEPROUNDS:
		for j in victims:
			if is_instance_valid(j) and faction.hostile.any(func(f): return f.vojniks.has(j)):
				var hit:bool = i == SWEEPROUNDS - 1 and Global.Random.randf() < j.getHitChance(self) ##맞는 판정은 마지막에 한 번만
				hitEffectClass.fire(getLayer(), self, j, hit)
				if hit:
					j.takeHit(1)
		await wait(SWEEPGAP)
	showShot(false)

func takeHit(Ramt:int)->void:
	hp -= Ramt
	visual.playHit()
	hitEffectClass.showPips(getLayer(), global_position, maxi(hp, 0), maxHp)
	if hp <= 0:
		fall()
	elif plan != plans.HOLD: ##맞은 적은 이번 행동을 잃음
		setPlan(plans.HOLD)

func fall()->void: ##쓰러짐. 규칙에서는 바로 빠지고, 그림만 잠깐 남아 넘어짐
	soundClass.play("fall")
	remove_child(visual)
	getLayer().add_child(visual)
	visual.global_transform = global_transform
	visual.area.collision_layer = 0 ##쓰러지는 그림은 안 눌리게
	var tween:Tween = visual.create_tween()
	tween.tween_property(visual, "rotation_degrees:z", 80.0, FALLTIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(visual.queue_free)
	leave()

func leave()->void: ##쓰러짐, 탈출이 함께 씀
	if cover.slot == self:
		cover.slot = null
	faction.vojniks.erase(self)
	queue_free()

func setPlan(Rplan:plans)->void: ##예고. 동작 직전에 멈춘 자세로 보여 줌
	plan = Rplan
	adjustDirection()
	visual.rotation_degrees.z = 0
	showShot(plan == plans.AIM)
	if plan == plans.ADVANCE:
		visual.rotation_degrees.z = 8
	elif plan == plans.ESCAPE:
		place(not lookingBack)

func runPlan()->void:
	var now:plans = plan
	setPlan(plans.HOLD)
	match now:
		plans.AIM:
			await fire()
		plans.ADVANCE:
			var foe:vojnikClass = getNearestFoe()
			if foe != null: ##같은 턴에 먼저 쏜 적이 마지막 아군을 쓰러뜨렸을 수 있음
				await stepTo(foe.getLayer())
		plans.ESCAPE:
			await runAway()

func fire()->void:
	var tgt:vojnikClass = pickTarget()
	if tgt == null:
		popText("놓침")
		return
	if role == roles.GUNNER:
		await sweep(tgt)
		return
	await shoot(tgt, Global.Random.randf() < tgt.getHitChance(self))

func getTargets()->Array[vojnikClass]:
	var targets:Array[vojnikClass] = []
	for i in getFoes():
		if canShoot(i):
			targets.append(i)
	return targets

func pickTarget()->vojnikClass: ##무게 = 1 + 2(가장 가까움) + 1(이번 턴에 사격함)
	var targets:Array[vojnikClass] = getTargets()
	if targets.is_empty():
		return null
	var nearest:int = 99
	for i in targets:
		nearest = mini(nearest, distanceTo(i))
	var weights:PackedFloat32Array = []
	for i in targets:
		weights.append(1.0 + (2.0 if distanceTo(i) == nearest else 0.0) + (1.0 if i.shotThisTurn else 0.0))
	return targets[Global.Random.rand_weighted(weights)]

func getHitChance(Rattacker:vojnikClass)->float: ##내가 맞을 확률
	if isCoveredFrom(Rattacker.getLayer()) == false:
		return 1.0
	return maxf(MINCHANCE, 1.0 - float(coverGauge) / GAUGEMAX)

func isCoveredFrom(Rlayer:layerClass)->bool:
	if Rlayer == getLayer():
		return false
	var toAttacker:Vector3 = getLayer().position.direction_to(Rlayer.position)
	return toAttacker.dot(-global_basis.z) >= COVERDOT

func isFlanked()->bool: ##지금 나를 쏠 수 있는 적 가운데 엄폐가 안 되는 적이 있나
	for i in getFoes():
		if i.canShoot(self) and isCoveredFrom(i.getLayer()) == false:
			return true
	return false

func isGaugeGrowing()->bool:
	return stayed < GROWTURNS

func updateGauge()->void: ##턴이 끝날 때 한 번
	coverGauge = clampi(coverGauge + (1 if isGaugeGrowing() else -1), 0, GAUGEMAX)
	stayed += 1

func stepTo(Rlayer:layerClass)->void:
	var next:layerClass = getLayer().firstSteps.get(Rlayer, getLayer())
	var empty:coverClass = next.getEmptyCover()
	if next != getLayer() and empty != null:
		await moveTo(empty)

func runAway()->void:
	var exit:layerClass = getLayer().get_parent().enemyExit
	if getLayer() == exit:
		faction.escapedCount += 1
		popText("도주")
		leave()
	else:
		await stepTo(exit)

func startTurn()->void:
	updateGauge()
	acted = false
	movedThisTurn = false
	shotThisTurn = false

func showShot(Rshooting:bool)->void:
	if Rshooting:
		visual.setTextures(shotback, shotfront)
	else:
		visual.setTextures(idleback, idlefront)

func popText(Rs:String)->void:
	var label:damageIndicator = TEXTSCENE.instantiate()
	getLayer().add_child(label) ##내가 사라져도 글은 남게 레이어에 붙임
	label.global_position = global_position + Vector3(0, 5, 0)
	label.pixel_size = 0.02 ##씬의 0.05는 연달아 뜰 때 글자끼리 겹침
	label.setText(Rs)
	label.set_process(false) ##움직임은 여기서. 빠르게 나타나 멈췄다가 흐려짐
	label.modulate = Color(0.8, 0.82, 0.8, 0)
	label.outline_modulate = Color(0, 0, 0, 0)
	var tween:Tween = label.create_tween()
	tween.set_parallel()
	tween.tween_property(label, "modulate:a", 1.0, 0.15)
	tween.tween_property(label, "outline_modulate:a", 0.8, 0.15)
	tween.tween_property(label, "position:y", label.position.y + 0.5, 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.chain().tween_interval(0.4)
	tween.chain().tween_property(label, "modulate:a", 0.0, 0.2)
	tween.tween_property(label, "outline_modulate:a", 0.0, 0.2)
	tween.chain().tween_callback(label.queue_free)

func wait(Rsec:float)->void: ##내가 사라지면 tween도 같이 멈춰서 오류가 안 남
	var tween:Tween = create_tween()
	tween.tween_interval(Rsec)
	await tween.finished



"""
func init(Rname:String, Rexp:float, Rmor:float, Rweapon:weaponClass)->void:
	self.vojnikName = Rname
	self.experience = Rexp
	self.morale = Rmor
	self.weapon = Rweapon
	
func Vojnik_activateVojnikArea3DbyFaction(Rfaction:factionClass)->void:
	if (faction == Rfaction):
		visual.activateArea()
		visual.redded()
func Vojnik_deactivateVojnikArea3DbyFaction(Rfaction:factionClass)->void:
	if (faction == Rfaction):
		visual.deactivateArea()
		visual.unredded()
	
func _ready() -> void:
	##dlatl
	manager = get_parent().manager
	
	visual.change_texture(idleback, idlefront)
	setDirection(isDirectionFlipped)

func shotTemp():
	visual.change_texture(shotback, shotfront)
	await get_tree().create_timer(0.4).timeout
	visual.change_texture(idleback, idlefront)
	
func iniialize()->void:
	updatePosition()
	
func _process(delta)->void: ##일단 상시로 돌림
	#updatePosition()
	pass
	
func seekTarget()->Array[vojnikClass]:
	for i in range(0, 2, 1): ##임시
		if not corridor.layers[layer.layerNum - 1].vojniks.is_empty():	
			return corridor.layers[layer.layerNum - 1].vojniks
	var empty:Array[vojnikClass]
	return empty
	
func updateMyInterFaceAP():
	if (MyInterface != null):
		MyInterface.updateAP()
	
func useAp(amt:float)->bool:
	if (ap - amt < 0): 
		print("ap모자람")
		indicateDamage("AP 부족")
		return false
	ap -= amt
	updateMyInterFaceAP()
	return true
	
func gainAp(amt:float)->bool:
	ap += amt
	if (ap > maxAp): ap = maxAp
	updateMyInterFaceAP()
	return true
	
func regenAp()->bool:
	return gainAp(apRegen)
	
func indicateDamage(Rs:String)->void:
	visual.indicateDamage(Rs)
	if manager.playerFaction.hostile.has(faction):
		manager.battle.viewportAssembly.setFocusVojnik(self)
		manager.battle.viewportAssembly.bookNullFocus(self)
	
# vojnikClass.gd
func setDirection(Rdirection: bool) -> void:
	isDirectionFlipped = Rdirection
	visual.set_direction(Rdirection)
	visual.adjustFront(layer)

func updatePosition()->void:
	set_position(cover.global_position) ##방향고려 일단 안함
	manager.interface.bakeVojniksControlAreas()
	
func setWeapon(Rweapon:weaponClass)->void:
	self.weapon = Rweapon

var on_move:Array[Callable]
func move(destination:coverClass, dir:bool)->String:
	var Svojnik:vojnikClass
	
	if (dir): 
		Svojnik = destination.vojnikBack
		print(Svojnik)
	else: 
		Svojnik = destination.vojnikFront
		print(Svojnik)
	if (Svojnik != null):
		print("already full")
		return "negative"
	
	for i in on_move.size():
		on_move[i].call()
	
	var oldCover: coverClass = cover
	#var distance:float = absf(layer.layerPos - destination.layer.layerPos) 
	#원래 layerPos로 시각적 거리랑 실제 거리랑 분리하려 했는데 안되것다 구찬아진다
	var distance:float = absf(layer.layerPos - destination.layer.layerPos) 
	var deltaTime = distance / (Global.GFCR.GlobalVojnikSpeed*(1+0.5*experience))
	corridor.someoneMoves(self, deltaTime, layer)
	if is_instance_valid(oldCover):
		oldCover.vojnikExited(self)
	cover = destination
	layer = destination.layer
	destination.vojnikEntered(self, dir)
	setDirection(!dir)
	updatePosition()
	
	return "positive"
	
	
func tempThrowGranata(tgtL:layerClass):
	tgtL.explosiveDamage(0.7, !isDirectionFlipped)


var on_attack:Array[Callable] ## C#의 Action같이 쓰려고 만듦
func attack(target:vojnikClass, delta:float)->String: 
	for i in on_attack.size():
		on_attack[i].call()
		
	shotTemp()
	var aimingFactor:float = experience/100 * morale/100
	##if (Global.Random.rand_weighted([aimingFactor, 1 - aimingFactor]) == 0):
	if (Global.Random.rand_weighted([aimingFactor, 1 - aimingFactor]) <= 2):
		var aimedPart:String
		## 신체부위 조준 - 머리/몸통/하복부/오른팔/왼팔/오른다리/왼다리
		aimedPart = Global.GFCR.BodyParts[Global.Random.rand_weighted([1 + aimingFactor*0.3, 1 + aimingFactor*0.5, 1 + aimingFactor*0.4, 1 + aimingFactor*0.2, 1 + aimingFactor*0.2, 1, 1])]
		var result:String = weapon.attack(target, aimedPart, delta)
		if (result == "hit"):
			print("hit")
			return "hit"
		elif (result == "he's dead"):
			print("he's dead(attacker)")
			return "he's dead"
		else:
			print("blocked")
			return "blocked"
	print("missed")
	target.indicateDamage("Miss")
	return "missed"
	
var on_counterAttack:Array[Callable] ## C#의 Action같이 쓰려고 만듦
func counterAttack(target:vojnikClass, delta:float, fromLayer:layerClass)->void:
	##피아, 사거리 확인하고 확률에 따라 공격하는 코드 넣기
	##내 세력의 적대세력에 포함된 놈이면
	if (faction.hostile.has(target.faction)):
		##숙련도, 사기 충분하면
		if (Global.Random.rand_weighted([experience/100 * morale/100, 1 - experience/100 * morale/100]) == 0):
			for i in on_counterAttack.size():
				on_counterAttack[i].call()
			attack(target, delta)
			shotTemp()
			##아직미완성
	
func freeMyInterface():
	if (MyInterface != null): await MyInterface.freeSelf()
	else: return

var on_die:Array[Callable] ## C#의 Action같이 쓰려고 만듦
func die()->void:
	##죽을 때 코드
	print("die(die func)")
	indicateDamage("무력화")
	visual.shakeSelf()
	
	for i in on_die.size():
		on_die[i].call()
		
	await freeMyInterface()
		
	await cover.vojnikDied(self)
	await manager.removeVojnik(self)
	await manager.interface.removeVojnikControlArea(self)
	await faction.removeVojnik(self)
	
	call_deferred("queue_free")


func unload()->void:
	call_deferred("queue_free")
"""
