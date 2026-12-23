extends battleEventClass ##측면 기습. 내 차례가 끝날 때 숨은 적이 나타나 바로 쏨

@export var ambusher:vojnikClass ##spawnTurn 0. cover는 숨어 있는 옆 통로
@export var victims:Array[layerClass] ##이 가운데 한 곳에 아군이 있으면 쏨
@export var blockers:Array[layerClass] ##이 모두에 아군이 있으면 들켜서 못 쏨. 비우면 못 막음

func action()->void:
	get_tree().current_scene.manager.addAmbush(ambusher, victims, blockers)
