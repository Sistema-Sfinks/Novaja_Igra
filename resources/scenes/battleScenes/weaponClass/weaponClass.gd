extends Node
class_name weaponClass
@export var weaponName:String
@export var range:float
@export var rpm:float
@export var damage:float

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
	
