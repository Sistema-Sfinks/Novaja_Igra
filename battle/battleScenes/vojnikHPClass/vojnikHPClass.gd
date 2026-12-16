extends Node
class_name vojnikHPClass
##나중에 요 분산을 어떻게 할지 걱정이다... 땜빵으로 멍텅구리코딩 해놓긴했는데
@export var dmgDistribution:Dictionary[String, distribution] = { 
	"head":distribution.new({
		"thorax":0.1,
	}),
	"thorax":distribution.new({
		"head":0.1,
		"stomach":0.1,
		"armL":0.1,
		"armR":0.1
	}),
	"stomach":distribution.new({
		"thorax":0.1,
		"legL":0.1,
		"legR":0.1
	}),
	"armR":distribution.new({
		"thorax":0.1
	}),
	"armL":distribution.new({
		"thorax":0.1
	}),
	"legR":distribution.new({
		"stomach":0.1
	}),
	"legL":distribution.new({
		"stomach":0.1
	})
}
@export var part:Dictionary[String, float] = {
	"head":3.0,
	"thorax":4.0,
	"stomach":3.0,
	"armR":2.0,
	"armL":2.0,
	"legR":3.0,
	"legL":3.0
}
@export var maxPart:Dictionary[String, float] = {
	"head":3.0,
	"thorax":4.0,
	"stomach":3.0,
	"armR":2.0,
	"armL":2.0,
	"legR":3.0,
	"legL":3.0
}
func checkDead()->String:
	if (part["head"] <= 0 || part["thorax"] <= 0):
		return "dead"
	else:
		return "alive"
var on_after_damagePart:Array[Callable] 
func damagePart(Dpart:String, amt:float)->String:
	if (amt < 0.05) :
		print("blocked(tooSmallAmt/avoidInfiniteRecur)")
		return "blocked(tooSmallAmt/avoidInfiniteRecur)"
	part[Dpart] -= amt
	get_parent().indicateDamage(str(-amt))
	get_parent().visual.shakeSelf()
	if (part[Dpart] < 0) :
		if (checkDead() == "dead"):
			return "dead"
		for key in part.keys():
			if (damagePart(key,dmgDistribution[Dpart].ratio[key]*amt)=="dead"):
				return "dead"
	for i in on_after_damagePart.size():
		on_after_damagePart[i].call()
	return "damaged"
		
	
