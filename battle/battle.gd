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
	interface.showHud(manager)
	interface.makeMinimapWith(battlePack.corridor)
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
	interface.viewportAssembly.S_vojnikClicked.disconnect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.disconnect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.disconnect(manager.select.bind(null))
	battlePack.queue_free.call_deferred()
	battlePack = null
	
func exitBattle()->void:
	eventManager.turnOff()
	Global.popPageFromStack()
	queue_free.call_deferred()

func showResult(Rwon:bool, Rtitle:String, Rreason:String)->void: ##전투를 멈추고 결과 창을 띄움
	eventManager.turnOff()
	manager.busy = true ##남은 클릭을 막음
	var lines:Array[String] = []
	if Rreason != "":
		lines.append(Rreason)
	var escaped:int = 0
	for i in manager.getEnemyFactions():
		escaped += i.escapedCount
	lines.append("버틴 차례 " + str(manager.turnCount - 1) + "   놓친 적 " + str(escaped))
	var keys:Dictionary[String, Callable] = {}
	if not Rwon:
		keys["다시 하기"] = retry
	keys["나가기"] = exitBattle
	var title:String = Rtitle
	if title == "":
		title = "임무 완료" if Rwon else "임무 실패"
	var window:resultClass = resultClass.new()
	interface.add_child(window)
	window.open(title, lines, keys)

func retry()->void: ##같은 스테이지를 처음부터
	cutSceneClass.skipsOpening = true
	var path:String = battlePack.scene_file_path
	exitBattle()
	Global.startBattle(load(path).instantiate())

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
