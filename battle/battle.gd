extends Node

@export var interface:battleInterface
@export var manager:battleManager








@export var isBattleLoaded:bool = false
@export var battleManagerScene = preload("uid://ct3gp0ofvpprw")

func loadBattle(battle:battleClass)->String:
	if (isBattleLoaded):
		return "anotherSceneIsRunning"
	else:
		##
		add_child(battle)
		
		var floor:floorClass = battle.floor
		var factions:Array[factionClass] = battle.factions
		var vojniks:Array[vojnikClass] = battle.vojniks
		battleManager = battleManagerScene.instantiate()
		add_child(battleManager)
		battleManager.initialize(battle, floor, factions, vojniks)
		battleManager.rootBattle = self
		isBattleLoaded = true
		return "loaded"
func unloadBattle()->String:
	if (isBattleLoaded):
		battleManager.unloadAll()
		isBattleLoaded = false
		return "Unloaded"
	else: return "noLoadedBattle"

func exitBattle()->void:
	unloadBattle()
	Global.popSceneStack()
	call_deferred("queue_free")
