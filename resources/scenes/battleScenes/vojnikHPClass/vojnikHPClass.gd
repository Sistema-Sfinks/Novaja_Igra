extends Node
class distribution:
	var ratio:Dictionary[String, float] = {
		"head":0,
		"thorax":0,
		"stomach":0,
		"armR":0,
		"armL":0,
		"legR":0,
		"legL":0
	}
	func _init(Rdict:Dictionary[String, float]):
		for i in ratio.keys():
			if (Rdict.get(i) != null):
				ratio[i] = Rdict[i] 
		
var dmgDistribution:Dictionary[String, distribution] = { ##export가 안된다는데 나중에 방법 찾으면 바꾸기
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
func checkDead()->String:
	if (part["head"] <= 0 || part["thorax"] <= 0):
		return "dead"
	else:
		return "alive"
func damageBody(Dpart:String, amt:float)->String:
	part[Dpart] -= amt
	if (part[Dpart] < 0) :
		if (checkDead() == "dead"):
			return "dead"
		for key in part.keys():
			if (damageBody(key,dmgDistribution[Dpart][key]*amt)=="dead"):
				return "dead"
	return "damaged"
		
	
