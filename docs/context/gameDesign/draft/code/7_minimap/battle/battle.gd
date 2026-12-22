extends Node

@onready var interface:battleInterface = $"%battleInterface"
@onready var manager:battleManager = $"%battleManager"
@onready var eventManager:battleEventManagerClass = $"%battleEventManager"
var battlePack:battleClass = null

var readied:bool = false

func _ready()->void:
	loadBattle()
	readied = true
	
func setBattlePack(Rbattle:battleClass)->void:
	if (battlePack != null):
		assert(false,"이미 가진 battleClass 있음")
		return
	battlePack = Rbattle
	add_child(battlePack)

func loadBattle()->void:
	var triggers:Array[battleTriggerClass] = battlePack.triggers
	battlePack.detachTriggers()
	eventManager.attachTriggers(triggers)
	var cutScenes:Dictionary[StringName, cutSceneClass] = battlePack.cutScenes
	battlePack.detachCutScene()
	interface.attachCutScenes(cutScenes)
	interface.viewportAssembly.setCursor(battlePack.corridor.entrance)
	manager.begin(battlePack)
	interface.makeMinimapWith(battlePack.corridor)
	manager.S_turnStarted.connect(interface.showTurn)
	interface.showTurn(1)
	interface.viewportAssembly.S_vojnikClicked.connect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.connect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.connect(manager.select.bind(null))
	eventManager.turnOn()
	
func unloadBattle()->void: ##여기에 Bmanager랑 Binterace등등 초기화하는 거 넣어야함
	eventManager.turnOff()
	eventManager.clearTrigger()
	interface.clearCutScene()
	manager.finish()
	interface.clearMinimap()
	manager.S_turnStarted.disconnect(interface.showTurn)
	interface.viewportAssembly.S_vojnikClicked.disconnect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.disconnect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.disconnect(manager.select.bind(null))
	battlePack.queue_free.call_deferred()
	battlePack = null
	
func exitBattle()->void:
	eventManager.turnOff()
	Global.popPageFromStack()
	queue_free.call_deferred()
	
"""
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
