extends Node3D
class_name vojnikClass

@export var cover:coverClass = null ##시작 배치지점 역할도 함께 수행함


@onready var faction:factionClass = get_parent()
@onready var visual:visualizer = $visualizer

#func _ready()->void:

func getLayer()->layerClass:
	return cover.getLayer()

func adjustDirection()->void:
	basis = cover.global_basis
	##임시. 가장 가까운 적이 있는 레이어 쪽으로 -z축을 돌리게 수정해야 함.
	if faction.factionName != "Regular":
		basis.z *= -1
		basis.x *= -1
	
func settle(Rcv:coverClass)->bool:
	if Rcv.slot != null:
		assert(false,"같은 초기 지점에 할당된 vojnik 존재") 
		return false
	if cover == null: assert(false,"초기 지점 지정 안된 vojnik 존재") 
	cover.slot = null
	Rcv.slot = self
	cover = Rcv
	adjustDirection()
	position = cover.global_position + basis*Vector3(0,0,0.3)
	return true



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
