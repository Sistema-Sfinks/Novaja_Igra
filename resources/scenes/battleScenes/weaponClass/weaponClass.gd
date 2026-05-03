extends Node
@export var weaponName:String
@export var range:float
@export var rpm:float
@export var damage:float

func attack(target:vojnikClass, part:String, delta:float):
	var totaldmg = delta / 60 * rpm * damage
	target.damage(part, totaldmg)
