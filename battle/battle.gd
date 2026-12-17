extends Node

@onready var interface:battleInterface = $"%battleInterface"
@onready var manager:battleManager = $"%battleManager"
var battlePack:battleClass = null


func loadBattle(Rbattle:battleClass)->void:
	if (battlePack != null):
		assert("이미 돌고있는 battleClass 있음")
		return
	
	battlePack = Rbattle
	add_child(Rbattle)
	
	
	
"""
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


'''
@export var isBattleLoaded:bool = false
'''
"""
