extends Node
@export var voinikName:String
@export var experience:float = 1
@export var morale:float = 100
@export var weapon:weaponClass
@export var hp:vojnikHPClass = vojnikHPClass.new() ##차피 유동성 없어서 괜찮을듯?
func _init(Rname:String, Rexp:float, Rmor:float, Rweapon:weaponClass):
	self.voinikName = Rname
	self.experience = Rexp
	self.morale = Rmor
	self.weapon = Rweapon
func setWeapon(Rweapon:weaponClass):
	self.weapon = Rweapon

var on_attack:Array[Callable] ## C#의 Action같이 쓰려고 만듦
func attack(target:vojnikClass, delta:float): 
	for i in on_attack.size() - 1:
		on_attack[i].call()
	var aimingFactor:float = experience/100 * morale/100
	
	var aimedPart:String
	## 신체부위 조준 - 머리/몸통/하복부/오른팔/왼팔/오른다리/왼다리
	aimedPart = Global.bodyParts[Global.Random.rand_weighted([1 + aimingFactor*0.3, 1 + aimingFactor*0.5, 1 + aimingFactor*0.4, 1 + aimingFactor*0.2, 1 + aimingFactor*0.2, 1, 1])]
	weapon.attack(target, aimedPart, delta)

var on_take_damage:Array[Callable] ## C#의 Action같이 쓰려고 만듦
func takeDamage(part:String, amt:float):
	if (hp.damagePart(part, amt) == "dead"):
		die()
	##데미지 입을 때 코드
	for i in on_take_damage.size() - 1:
		on_take_damage[i].call()

var on_die:Array[Callable] ## C#의 Action같이 쓰려고 만듦
func die():
	##죽을 때 코드
	for i in on_die.size() - 1:
		on_die[i].call()
	self.queue_free()
