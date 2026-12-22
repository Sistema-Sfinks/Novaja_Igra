extends Node
class_name factionClass

@export var factionName:String
@export var hostile:Array[factionClass]
@export var friendly:Array[factionClass]
var vojniks:Array[vojnikClass]

func _ready()->void:
	var childs:Array[Node] = get_children()
	for i in childs:
		if i is vojnikClass:
			vojniks.append(i)
			

func checkEmpty()->bool:
	return vojniks.is_empty()

func initializeVojniks()->void:
	for i in vojniks:
		i.settle(i.cover)



"""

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
	var arr:Array[vojnikClass]
	for i in vojniks:
		arr = i.seekTarget()
		if arr.is_empty():
			manager.order_move(i, i.corridor.layers[i.layer.layerNum - 1].covers[0], -1) ##임시
		else: manager.order_attack(i, arr[0])
		await get_tree().create_timer(0.3).timeout
	
	
	##
	endTurn()
	
func endTurn()->void:
	manager.rollTurn()

func unload()->void:
	call_deferred("queue_free")
"""
