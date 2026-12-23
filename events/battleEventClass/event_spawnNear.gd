extends battleEventClass ##적 하나를, 아군이 보이는 자리에 골라서 내보냄. 꼭 마주쳐야 하는 적에 씀

@export var vojnik:vojnikClass ##spawnTurn 0
@export var spots:Array[coverClass] ##후보. 두 칸 안의 곧은 길에 아군이 있는 첫 자리를 씀

func action()->void:
	var manager:battleManager = get_tree().current_scene.manager
	for i in spots:
		var layer:layerClass = i.getLayer()
		if i.slot == null and manager.playerFaction.vojniks.any(func(v): return layer.straights[v.getLayer()] and layer.distances[v.getLayer()] <= 2):
			vojnik.cover = i
			break
	vojnik.spawnTurn = manager.turnCount
	vojnik.faction.spawnFor(manager.turnCount)
