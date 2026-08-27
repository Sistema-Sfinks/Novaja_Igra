extends Node
class_name factionClass
@export var factionName:String
@export var hostile:Array[factionClass]
@export var friendly:Array[factionClass]
@export var vojniks:Array[vojnikClass]
var manager:battleManager
var isPlayer:bool = false
##팩션 고유 특성도 나중에 추가


##얘를 지휘관AI처박는 클래스로 쓸거임

func removeVojnik(Rvojnik:vojnikClass)->void:
	if (vojniks.has(Rvojnik) == true):
		vojniks.erase(Rvojnik)

func setPlayer(isP:bool)->void:
	isPlayer = isP

func regenAp()->void:
	for i in vojniks:
		i.regenAp()

func gainTurn()->void:
	regenAp()
	if (isPlayer): return
	if vojniks.size() <= 0: 
		endTurn()
		return
	##적ai코드?
	
	##
	endTurn()
	
func endTurn()->void:
	manager.rollTurn()

func unload()->void:
	call_deferred("queue_free")
