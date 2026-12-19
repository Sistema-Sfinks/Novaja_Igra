extends Node

@onready var interface:battleInterface = $"%battleInterface"
@onready var manager:battleManager = $"%battleManager"
@onready var eventManager:eventManagerClass = $"%eventManager"
var battlePack:battleClass = null

func _ready()->void:
	loadBattle()
	
func setBattlePack(Rbattle:battleClass)->void:
	if (battlePack != null):
		assert("이미 가진 battleClass 있음")
		return
	battlePack = Rbattle
	add_child(battlePack)

func loadBattle()->void:
	eventManager.addTriggers(battlePack.triggers)
	
	
	
"""
	var vojniks:Array[vojnikClass] = battle.vojniks
	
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
