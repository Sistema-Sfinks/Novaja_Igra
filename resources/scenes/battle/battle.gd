extends Node
@export var isBattleLoaded:bool = false
@export var battleManagerScene = preload("uid://ct3gp0ofvpprw")
@export var battleManager:Node
func loadBattle(battle:battleClass)->String:
	if (isBattleLoaded):
		##
		var floor:floorClass = battle.floor
		var factions:Array[factionClass] = battle.factions
		var vojniks:Array[vojnikClass] = battle.vojniks
		battleManager = battleManagerScene.instantiate()
		add_child(battleManager)
		battleManager.initialize(floor, factions, vojniks)
		isBattleLoaded = true
		return "loaded"
	else: return "anotherSceneIsRunning"
func unloadBattle()->String:
	if (isBattleLoaded):
		battleManager.unloadAll()
		isBattleLoaded = false
		return "Unloaded"
	else: return "noLoadedBattle"
