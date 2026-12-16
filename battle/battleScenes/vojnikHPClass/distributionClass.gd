extends Node

class_name distribution
@export var ratio:Dictionary[String, float] = {
	"head":0,
	"thorax":0,
	"stomach":0,
	"armR":0,
	"armL":0,
	"legR":0,
	"legL":0
}
#func _init(Rdict:Dictionary[String, float]={
	#"head":0,
	#"thorax":0,
	#"stomach":0,
	#"armR":0,
	#"armL":0,
	#"legR":0,
	#"legL":0})->void:
func _init(Rdict:Dictionary[String, float]=ratio)->void:
	print("distribution init entered")
	for i in ratio.keys():
		if (Rdict.get(i) != null):
			ratio[i] = Rdict[i] 
