extends battleEventClass ##안 보이는 곳에서 수류탄이 날아듦. 아군이 가장 많이 모인 칸에 떨어짐. 못 막음

@export var doors:Array[layerClass] ##날아오는 쪽. 떨어질 칸에서 가까운 것을 씀

func action()->void:
	var manager:battleManager = get_tree().current_scene.manager
	var target:layerClass = null
	for i in manager.playerFaction.vojniks:
		var layer:layerClass = i.getLayer()
		if not manager.hasGrenade(layer) and (target == null or count(manager, layer) > count(manager, target)):
			target = layer
	if target == null:
		return
	var from:layerClass = doors[0]
	for i in doors:
		if i.distances.get(target, 99) < from.distances.get(target, 99):
			from = i
	manager.addGrenade(grenadeClass.throwTo(target, from.global_position + Vector3(0, -1, 0)))

func count(Rmanager:battleManager, Rlayer:layerClass)->int:
	return Rmanager.playerFaction.vojniks.filter(func(v): return v.getLayer() == Rlayer).size()
