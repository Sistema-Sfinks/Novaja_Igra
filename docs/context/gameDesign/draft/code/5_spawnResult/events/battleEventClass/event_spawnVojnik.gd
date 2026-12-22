extends battleEventClass

@export var vojniks:Array[vojnikClass] ##spawnTurn을 0으로 둔 병력들

func action()->void:
	var turn:int = get_tree().current_scene.manager.turnCount
	for i in vojniks:
		i.spawnTurn = turn ##이제 나와도 됨. 자리가 없으면 다음 턴에 다시 해 봄
		i.faction.spawnFor(turn)
