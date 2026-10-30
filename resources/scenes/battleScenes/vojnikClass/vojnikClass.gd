extends Node3D
class_name vojnikClass
@export var vojnikName:String
@export var faction:factionClass
@export var experience:float = 1
@export var morale:float = 100
@export var weapon:weaponClass
@export var hp:vojnikHPClass ##이제보니 그냥 노드 하나 만들어서 @export에 놓는게 나을듯-> = vojnikHPClass.new() ##차피 유동성 없어서 괜찮을듯?
@export var maxAp:float
@export var ap:float
@export var apRegen:float
@export var cover:coverClass
@export var layer:layerClass
@export var corridor:corridorClass
@export var MyInterface:vojnikInterfaceButton
@export var visual:visualVojnikClass
var manager:battleManager
@export var isDirectionFlipped:bool = false
##부스용 임시
@export var idleback:Texture
@export var idlefront:Texture
@export var shotback:Texture
@export var shotfront:Texture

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
		

var on_take_damage:Array[Callable] ## C#의 Action같이 쓰려고 만듦
func takeDamage(part:String, amt:float)->String:
	##데미지 입을 때 코드
	for i in on_take_damage.size():
		on_take_damage[i].call()
	
	##엄폐물이 가려주는지, 얼마나 amt 줄이는지 더 자세하게 하기
	amt -= cover.protectionFactor.ratio[part]
	if (amt <= 0):
		print("blocked")
		indicateDamage("Blocked")
		return "blocked"
		##맞춘거 표시 띄워주는 거 호출
	if (hp.damagePart(part, amt) == "dead"):
		print("dead(takeDamage)")
		die()
		return "dead"
		##맞춘거 표시 띄워주는 거 호출
	print(amt)
	return "hit"
	##맞춘거 표시 띄워주는 거 호출
	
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
