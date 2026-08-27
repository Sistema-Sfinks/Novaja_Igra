extends Node
class_name weaponClass
@export var weaponName:String
@export var maxRange:float ##그냥range로하니까 파이썬 range랑 겹쳐서 maxRange로함
#거리단위니까 보편 레이어 간격(10)기준으로는 50이어야 5레이어
@export var rpm:float
@export var damage:float
@export var apUsagePerRound:float

func attack(target:vojnikClass, part:String, delta:float)->String:
	var rounds:float = delta / 60 * rpm
	var isHit:bool = false
	var isDead:bool = false
	for i in rounds:
		var result:String = target.takeDamage(part, damage)
		if (result == "hit"):
			isHit = true;
		if (result == "dead"):
			isDead = true
			break
	if (isDead):
		return "he's dead"
	if (isHit):
		return "hit"
	else: return "miss" 
	
