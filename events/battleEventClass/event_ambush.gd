extends battleEventClass ##측면 기습. 내 차례가 끝날 때 숨은 적이 나타나 바로 쏨

@export var ambusher:vojnikClass ##spawnTurn 0. cover는 숨어 있는 옆 통로
@export var victims:Array[layerClass] ##이 가운데 한 곳에 아군이 있으면 쏨
@export var blockers:Array[layerClass] ##이 모두에 아군이 있으면 들켜서 못 쏨. 비우면 못 막음
@export var lesson:tutorialStepClass ##쏜 다음 내 차례에 띄울 안내. 같은 것을 여러 기습에 걸면 한 번만 뜸

func action()->void:
	get_tree().current_scene.manager.addAmbush(ambusher, victims, blockers, lesson)
