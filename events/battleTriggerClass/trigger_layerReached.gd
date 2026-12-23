extends battleTriggerClass ##정해 둔 레이어에 누가 들어가면 발동. 증원, 무전, 컷신에 씀

@export var layers:Array[layerClass] ##이 가운데 하나라도
@export var byEnemy:bool = false ##끄면 아군, 켜면 적이 들어갔을 때

func check()->bool:
	var manager:battleManager = get_tree().current_scene.manager
	var factions:Array[factionClass] = [manager.playerFaction]
	if byEnemy:
		factions = manager.getEnemyFactions()
	for f in factions:
		for i in f.vojniks:
			if layers.has(i.getLayer()):
				return true
	return false
