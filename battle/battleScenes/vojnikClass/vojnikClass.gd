extends Node3D
class_name vojnikClass

@export var cover:coverClass = null ##시작 배치지점 역할도 함께 수행함


@export var title:String = "대원" ##카드에 적히는 이름
enum roles {SHOOTER, RUNNER, GUNNER, GRENADIER} ##사격조, 도주조, 자동소총(연달아 쏨), 수류탄(다 던지면 사격)
enum plans {HOLD, AIM, ADVANCE, ESCAPE, THROW} ##제자리, 겨눔, 다가옴, 도주, 투척
@export var role:roles = roles.SHOOTER
@export var spawnTurn:int = 1 ##몇 턴에 나타나나. 1이면 처음부터, 0이면 event_spawnVojnik이 부를 때
@export var maxHp:int = 2
@export var fireRange:int = 2 ##칸
@export var holds:bool = false ##자리를 지킴. 쏠 상대가 없어도 안 다가감
@export var rides:bool = false ##차에 탐. 스스로는 못 움직이고 쏘기만 함
@export var drives:bool = false ##운전하는 사람. 행동할 수 없고, 적이 노리지도 않음
@export var vehicle:bool = false ##차 자체. 병력 카드로 골라 차선이나 앞 칸으로 옮김
@export var grenades:int = 2 ##GRENADIER만 씀
@export var idleback:Texture2D ##이 넷은 vojnikClass.tscn에 이미 지정돼 있음
@export var idlefront:Texture2D
@export var shotback:Texture2D
@export var shotfront:Texture2D
@export var sideidle:Texture2D ##화면 왼쪽을 보는 옆모습. 오른쪽은 뒤집어 씀. 비우면 앞뒤 그림을 비스듬히 세움
@export var sideshot:Texture2D
@export var fallfront:Texture2D ##맞고 뒤로 넘어가는 앞모습. 비우면 서 있는 그림을 접어 쓰러뜨림
@export var fallback:Texture2D ##맞고 앞으로 넘어가는 뒷모습. 비우면 서 있는 그림째로 넘어감
@export var throwfront:Texture2D ##던지려는 앞모습. 비우면 겨누는 그림을 뒤로 젖힘

const MOVETIME:float = 0.3
const SHOTTIME:float = 0.35
const TEXTFADEIN:float = 0.25
const TEXTSTAY:float = 0.5
const TEXTFADEOUT:float = 0.45
const FLANKMULTIPLIER:int = 2 ##엄폐 안 되는 쪽에서 맞으면
const GUNNERDAMAGE:int = 2 ##자동소총
const BURSTROUNDS:int = 4
const BURSTGAP:float = 0.12
const THROWRANGE:int = 2 ##칸
static var dropChance:float = 0.5 ##던지려다 맞으면 자기 자리에 떨어뜨릴 확률
const TEXTSCENE:PackedScene = preload("res://battle/battleScenes/damageIndicator/damageIndicator.tscn")

const GAUGEMAX:int = 5
const GAUGESTART:int = 4
const RIDESTART:int = 3 ##달리는 차 위
const GROWTURNS:int = 2 ##새 엄폐물에서 이만큼은 차고, 그 뒤로 깎임
const MINCHANCE:float = 0.1
const COVERDOT:float = 0.5 ##정면에서 60도 안에서 온 공격만 막음
var coverGauge:int = GAUGESTART
var stayed:int = 0 ##도착한 뒤 지난 턴

var hp:int
var plan:plans = plans.HOLD ##다음 적 턴에 할 일. 자세로 보여 줌
var lookingBack:bool = false ##레이어 앞쪽(-z)의 반대를 보나
var handGrenade:Sprite3D = null
var acted:bool = false ##이번 턴에 행동했나
var movedThisTurn:bool = false
var shotThisTurn:bool = false

@onready var faction:factionClass = get_parent()
@onready var visual:visualizer = $visualizer

func _ready()->void:
	acted = drives
	hp = maxHp

func getLayer()->layerClass:
	return cover.getLayer()

func distanceTo(Rvojnik:vojnikClass)->int:
	return getLayer().distances.get(Rvojnik.getLayer(), 99)

func getFoes()->Array[vojnikClass]:
	var foes:Array[vojnikClass] = []
	for i in faction.hostile:
		for j in i.vojniks:
			if j.isTarget():
				foes.append(j)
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
	if rides: ##차체 뒤로 윗몸이 보이게 올려 앉힘
		position = cover.global_position + basis * Vector3(0, 2.3, -0.4)
		visual.scale = Vector3.ONE * 0.6
		if not isTarget(): ##차 그림에 이미 있음. 눌리지도 않게
			visual.position.y = -60
		for i in [visual.front, visual.back]: ##차와 앞뒤가 뒤바뀌지 않게 깊이를 남김
			i.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
			i.render_priority = 1 ##흘러가는 바닥이 나중에 그려져 덮지 않게

func settle(Rcv:coverClass)->bool:
	if Rcv.slot != null:
		assert(false,"같은 초기 지점에 할당된 vojnik 존재") 
		return false
	if cover == null: assert(false,"초기 지점 지정 안된 vojnik 존재") 
	if cover.slot == self: ##내가 앉은 자리일 때만 비움
		cover.slot = null
	Rcv.slot = self
	cover = Rcv
	coverGauge = RIDESTART if rides else GAUGESTART
	stayed = 0
	adjustDirection()
	return true

func hideAway()->void: ##등장 전. 안 보이고 안 눌리는 먼 곳에 둠
	visible = false
	position = Vector3(0, -1000, 0)

func isTarget()->bool: ##적이 쏘거나 다칠 수 있나
	return not vehicle and not drives

func canMoveTo(Rcv:coverClass)->bool:
	if rides and (not vehicle or not Rcv is jeepCoverClass or not isOnward(Rcv.getLayer())):
		return false
	return Rcv.slot == null and getLayer().distances.get(Rcv.getLayer(), 99) <= 1

func isOnward(Rlayer:layerClass)->bool: ##차는 뒤로 물러나지 않음
	var goal:Array[layerClass] = get_tree().current_scene.manager.destination
	return goal.is_empty() or Rlayer.distances.get(goal[0], 0) <= getLayer().distances.get(goal[0], 0)

func canShoot(Rtgt:vojnikClass)->bool:
	if not isTarget():
		return false
	var from:layerClass = getLayer()
	var to:layerClass = Rtgt.getLayer()
	return from.distances.get(to, 99) <= fireRange and from.straights[to]

func whyCannotShoot(Rtgt:vojnikClass)->String: ##못 쏘는 까닭. 쏘려던 병력 위에 띄움
	if drives:
		return "행동 불가"
	if vehicle:
		return "이동만 가능"
	if getLayer().distances.get(Rtgt.getLayer(), 99) > fireRange:
		return "사거리를 벗어남"
	return "시야에서 벗어남" ##길이 꺾여서 안 보임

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
	faceTo(Rtgt)
	showShot(true)
	hitEffectClass.fire(getLayer(), self, Rtgt, Rhit)
	if Rhit:
		Rtgt.takeHit(getDamageTo(Rtgt))
	else:
		Rtgt.popText("빗나감")
	await wait(SHOTTIME)
	faceTo(null)
	showShot(false)

func faceTo(Rtgt:vojnikClass)->void: ##쏘는 동안 그림만 상대 쪽으로 돌림. 엄폐 방향은 그대로. null이면 되돌림
	var way:Vector3 = Vector3.ZERO
	if Rtgt != null:
		way = Rtgt.global_position - global_position
		way.y = 0
	visual.aimWay = way.normalized()

func getDamageTo(Rtgt:vojnikClass)->int: ##누구든 엄폐 안 되는 쪽(옆, 뒤, 같은 레이어)에서 쏘면 두 배
	var damage:int = GUNNERDAMAGE if role == roles.GUNNER else 1
	if not Rtgt.isCoveredFrom(getLayer()):
		damage *= FLANKMULTIPLIER
	return damage

func burst(Rtgt:vojnikClass, Rsure:bool = false)->void: ##자동소총. 고른 한 명에게 연달아 쏨. 맞는지는 한 번만 정하고, 맞으면 뒤쪽 두 발이 맞은 것으로 보임
	shotThisTurn = true
	coverGauge = maxi(coverGauge - 1, 0)
	faceTo(Rtgt)
	showShot(true)
	var hit:bool = Rsure or Global.Random.randf() < Rtgt.getHitChance(self)
	for i in BURSTROUNDS:
		var last:bool = i == BURSTROUNDS - 1
		hitEffectClass.fire(getLayer(), self, Rtgt, hit and i >= BURSTROUNDS - 2, "rifle")
		if last and hit:
			Rtgt.takeHit(getDamageTo(Rtgt))
		elif last:
			Rtgt.popText("빗나감")
		await wait(BURSTGAP)
	await wait(SHOTTIME - BURSTGAP)
	faceTo(null)
	showShot(false)

func takeHit(Ramt:int)->void:
	if not isTarget():
		return
	hp -= Ramt
	if plan == plans.THROW: ##손에 든 수류탄
		tryDrop()
	visual.playHit()
	if hp > 0:
		popText("체력 %d" % hp)
	if hp <= 0:
		fall()
	elif plan != plans.HOLD: ##맞은 적은 이번 행동을 잃음
		setPlan(plans.HOLD)

func tryDrop()->void: ##안전핀을 뽑은 채 맞으면 가끔 자기 발밑에 떨어뜨림
	var manager:battleManager = get_tree().current_scene.manager
	if not manager.sureDrop and Global.Random.randf() >= dropChance:
		return
	manager.sureDrop = false
	grenades -= 1
	var feet:Vector3 = Vector3.INF if getFoeRide() == null else getLayer().to_local(global_position) + Vector3(0, 0.1, 0.5) ##수송기 안이면 발밑에
	manager.addGrenade(grenadeClass.throwTo(getLayer(), global_position + Vector3(0, 3.5, 0), feet))
	popText("수류탄을 떨어뜨림")

func getFoeRide()->jeepCoverClass: ##상대가 탄 차의 자리. 없으면 null
	for i in faction.hostile:
		for j in i.vojniks:
			if j.vehicle:
				return j.cover
	return null

func getThrowLayer()->layerClass: ##아군(플레이어)이 가장 많이 모인 곳. 자기 편이 있거나 이미 떨어진 곳에는 안 던짐
	var ride:jeepCoverClass = getFoeRide()
	if ride != null: ##달리는 차에는 앞길에 던짐
		return ride.getAhead()
	var best:layerClass = null
	var most:int = 0
	for i in getFoes():
		var layer:layerClass = i.getLayer()
		var far:int = getLayer().distances.get(layer, 99)
		if far < 1 or far > THROWRANGE or not getLayer().straights[layer]:
			continue
		if get_tree().current_scene.manager.hasGrenade(layer) or layer.covers.any(func(c): return c.slot != null and c.slot.faction == faction):
			continue
		var count:int = layer.covers.filter(func(c): return c.slot != null).size()
		if count > most:
			most = count
			best = layer
	return best

func throwGrenade()->void:
	var spot:layerClass = getThrowLayer()
	if spot == null:
		popText("놓침")
		return
	grenades -= 1
	var manager:battleManager = get_tree().current_scene.manager
	var ride:jeepCoverClass = getFoeRide()
	if ride == null:
		manager.addGrenade(grenadeClass.throwTo(spot, global_position + Vector3(0, 4.5, 0)))
	else: ##지금 차선 앞에. 이미 있으면 다른 차선
		var lane:jeepCoverClass = ride
		if manager.grenades.any(func(i): return i.lane == ride.lane):
			lane = ride.getLanes().filter(func(i): return i != ride).pick_random()
		var thrown:grenadeClass = grenadeClass.throwTo(spot, global_position + Vector3(0, 4.5, 0), Vector3(lane.position.x, grenadeClass.FLOORY, 2.5))
		thrown.lane = lane.lane
		manager.addGrenade(thrown)
	await wait(grenadeClass.FLIGHT + 0.15)

func fall()->void: ##쓰러짐. 규칙에서는 바로 빠지고, 무너지는 그림은 fallEffectClass가 따로 보임
	soundClass.play("fall")
	var backShown:bool = visual.back.global_basis.z.dot(faceCameraClass.getLook()) > 0
	var isSide:bool = backShown and visual.sideTexture != null and visual.back.texture == visual.sideTexture
	fallEffectClass.play(getLayer(), visual.back if backShown else visual.front, global_position, backShown, fallfront if not backShown or isSide or fallback == null else fallback) ##옆에서 봐도 넘어가는 그림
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
	showHandGrenade(plan == plans.THROW and throwfront == null)
	if plan == plans.THROW:
		if throwfront != null:
			visual.setTextures(idleback, throwfront)
		else:
			visual.rotation_degrees.z = -14 ##총을 겨누지 않고 몸을 젖힘
	elif plan == plans.ESCAPE:
		place(not lookingBack)

func showHandGrenade(Rshow:bool)->void: ##던지는 그림이 없을 때 머리 옆에 들고 있는 것으로 보임
	if handGrenade == null and Rshow:
		handGrenade = grenadeClass.makeSprite(grenadeClass.INHAND, 1.5)
		handGrenade.position = Vector3(-0.9, 3.75, 0) ##앞에서 보면 화면 오른쪽. 총을 든 손의 반대
		visual.add_child(handGrenade)
	if handGrenade != null:
		handGrenade.visible = Rshow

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
		plans.THROW:
			await throwGrenade()

func fire()->void:
	var tgt:vojnikClass = pickTarget()
	if tgt == null:
		popText("놓침")
		return
	await get_tree().current_scene.manager.focus(tgt.getLayer(), getLayer()) ##맞는 쪽을 보여 줌
	if not is_instance_valid(tgt) or get_tree().current_scene.manager.pack == null:
		return
	if role == roles.GUNNER:
		await burst(tgt)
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
	acted = drives
	movedThisTurn = false
	shotThisTurn = false

func showShot(Rshooting:bool)->void:
	if Rshooting:
		visual.setTextures(shotback, shotfront, sideshot)
	else:
		visual.setTextures(idleback, idlefront, sideidle)

func popText(Rs:String)->void:
	var label:damageIndicator = TEXTSCENE.instantiate()
	getLayer().add_child(label) ##내가 사라져도 글은 남게 레이어에 붙임
	label.global_position = global_position + Vector3(0, 5, 0)
	label.pixel_size = 0.02 ##씬의 0.05는 연달아 뜰 때 글자끼리 겹침
	label.setText(Rs)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED ##뒤돌아봐도 거울처럼 뒤집히지 않게
	label.set_process(false) ##씬의 위로 올라가는 움직임을 끔
	label.modulate = Color(0.8, 0.82, 0.8, 0)
	label.outline_modulate = Color(0, 0, 0, 0)
	var tween:Tween = label.create_tween() ##제자리에서 희미하게 나타났다가 희미하게 사라짐
	tween.set_parallel()
	tween.tween_property(label, "modulate:a", 1.0, TEXTFADEIN)
	tween.tween_property(label, "outline_modulate:a", 0.8, TEXTFADEIN)
	tween.chain().tween_interval(TEXTSTAY)
	tween.chain().tween_property(label, "modulate:a", 0.0, TEXTFADEOUT)
	tween.tween_property(label, "outline_modulate:a", 0.0, TEXTFADEOUT)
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
