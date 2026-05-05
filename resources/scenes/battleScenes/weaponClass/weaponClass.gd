extends Node
class_name weaponClass
@export var weaponName:String
@export var range:float
@export var rpm:float
@export var damage:float

func attack(target:vojnikClass, part:String, delta:float)->String:
	var totaldmg = delta / 60 * rpm * damage
	if (target.takeDamage(part, totaldmg) == "hit"):
		return "hit"
	else:
		return "blocked"
	
