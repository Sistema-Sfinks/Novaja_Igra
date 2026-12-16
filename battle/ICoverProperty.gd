extends IBattleProperty
class_name ICoverProperty

@export var protection:partsFactor

func carryProtection(IN:Array[float], Rpart:Global.parts)->void:
	IN[0] = protection.arr[Rpart] ##맞나?
