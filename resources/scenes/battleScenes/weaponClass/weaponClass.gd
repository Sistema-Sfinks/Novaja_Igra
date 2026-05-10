extends Node
class_name weaponClass
@export var weaponName:String
@export var range:float
@export var rpm:float
@export var damage:float

func attack(target:vojnikClass, part:String, delta:float):
	var rounds = delta / 60 * rpm
	for i in rounds:
		target.takeDamage(part, damage) == "hit"
			
	
