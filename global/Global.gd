extends Node
##오토로드
enum parts {
	HEAD,
	THORAX,
	STOMACH,
	LARM,
	RARM,
	LLEG,
	RLEG
}
class HP:
	const MAXHEAD:float = 3
	var head:float:
		set(val): head = clampf(val, 0, MAXHEAD)
	const MAXTHORAX:float = 4
	var thorax:float:
		set(val): thorax = clampf(val, 0, MAXTHORAX)
	const MAXSTOMACH:float = 3
	var stomach:float:
		set(val): stomach = clampf(val, 0, MAXSTOMACH)
	const MAXARM:float = 2
	var larm:float:
		set(val): larm = clampf(val, 0, MAXARM)
	var rarm:float:
		set(val): rarm = clampf(val, 0, MAXARM)
	const MAXLEG:float = 3
	var lleg:float:
		set(val): lleg = clampf(val, 0, MAXLEG)
	var rleg:float:
		set(val): rleg = clampf(val, 0, MAXLEG)
	func _init(RD:Dictionary[parts, float])->void:
		if RD.has(parts.HEAD):
			self.head = RD[parts.HEAD]
		if RD.has(parts.THORAX):
			self.thorax = RD[parts.THORAX]
		if RD.has(parts.STOMACH):
			self.stomach = RD[parts.STOMACH]
		if RD.has(parts.LARM):
			self.larm = RD[parts.LARM]
		if RD.has(parts.RARM):
			self.rarm = RD[parts.RARM]
		if RD.has(parts.LLEG):
			self.lleg = RD[parts.LLEG]
		if RD.has(parts.RLEG):
			self.rleg = RD[parts.RLEG]
	func setHP(
		Rh:float, Rth:float, Rst:float, 
		Rlar:float, Rrar:float, Rllg:float, Rrlg:float
		)->void:
		self.head = Rh
		self.thorax = Rth
		self.stomach = Rst
		self.larm = Rlar
		self.rarm = Rrar
		self.lleg = Rllg
		self.rleg = Rrlg
	func addHP(
		Rh:float, Rth:float, Rst:float, 
		Rlar:float, Rrar:float, Rllg:float, Rrlg:float
		)->void:
		self.head += Rh
		self.thorax += Rth
		self.stomach += Rst
		self.larm += Rlar
		self.rarm += Rrar
		self.lleg += Rllg
		self.rleg += Rrlg
	func addHPAsDict(RD:Dictionary[parts, float])->void:
		if RD.has(parts.HEAD):
			self.head += RD[parts.HEAD]
		if RD.has(parts.THORAX):
			self.thorax += RD[parts.THORAX]
		if RD.has(parts.STOMACH):
			self.stomach += RD[parts.STOMACH]
		if RD.has(parts.LARM):
			self.larm += RD[parts.LARM]
		if RD.has(parts.RARM):
			self.rarm += RD[parts.RARM]
		if RD.has(parts.LLEG):
			self.lleg += RD[parts.LLEG]
		if RD.has(parts.RLEG):
			self.rleg += RD[parts.RLEG]
	func isDead()->bool:
		if head <= 0 || thorax <= 0:
			return true
		return false
	static var Standard:HP = HP.new({
		parts.HEAD:MAXHEAD,
		parts.THORAX:MAXTHORAX,
		parts.STOMACH:MAXSTOMACH,
		parts.LARM:MAXARM,
		parts.RARM:MAXARM,
		parts.LLEG:MAXLEG,
		parts.RLEG:MAXLEG
	}):
		set(val): pass


static var distribution:Dictionary[parts,partsFactor] = {
	parts.HEAD:partsFactor.new({parts.THORAX:0.1}),
	parts.THORAX:partsFactor.new({
		parts.HEAD:0.1, 
		parts.STOMACH:0.1, 
		parts.LARM:0.1, 
		parts.RARM:0.1}),
	parts.STOMACH:partsFactor.new({
		parts.THORAX:0.1,
		parts.LLEG:0.1, 
		parts.RLEG:0.1}),
	parts.LARM:partsFactor.new({parts.THORAX:0.1}),
	parts.RARM:partsFactor.new({parts.THORAX:0.1}),
	parts.LLEG:partsFactor.new({parts.STOMACH:0.1}),
	parts.RLEG:partsFactor.new({parts.STOMACH:0.1})
}:
	set(val): pass
	
class hitState:
	var amt:float
	var part:parts
	var propagated:bool = true
	var distributionFactor:float = 1



const vojnikAnimStates = {
	IDLE = "idle",
	ATTACK = "attack",
	MOVE = "move"
}

@onready var root = get_tree().root

var pageStack:Array[Node]

func stackFindIndexByName(Rname:StringName)->int:
	for idx:int in range(0,pageStack.size(),1):
		if pageStack[idx].name == Rname:
			return idx
	return -1

func loadSceneNode(RNode:Node)->void:
	root.add_child(RNode)
	#pushPageToStack(currentScene)
	#currentScene = RNode
func loadPage(Rpage:pageResource)->void:
	GlobalEffectCanvasLayer.startFadeOut()
	var index:int = stackFindIndexByName(Rpage.name)
	if index == -1:
		var newScene:Node = load(Rpage.sceneUID).instantiate()
		loadSceneNode(newScene)
		get_tree().current_scene = newScene
	else:
		popPageFromStackByIndex(index)
	
func popPageFromStackByIndex(Rindex:int)->Node:
	if pageStack.is_empty():
		return
	GlobalEffectCanvasLayer.startFadeOut()
	var adopted:Node = pageStack[Rindex]
	pageStack.erase(adopted)
	root.add_child(adopted)
	get_tree().current_scene = adopted
	#currentScene.call_deferred("queue_free")
	#currentScene = adopted
	###임시코드
	#adopted._enter_tree()
	return adopted

func popPageFromStack()->void:
	if pageStack.is_empty():
		return
	GlobalEffectCanvasLayer.startFadeOut()
	var adopted:Node = pageStack.pop_back()
	root.add_child(adopted)
	get_tree().current_scene = adopted
	#currentScene.call_deferred("queue_free")
	#currentScene = adopted
	###임시코드
	#adopted._enter_tree()

func pushPageToStack(orphan:Node)->void:
	pageStack.push_back(orphan)
	root.remove_child(orphan)
	

const battlePage:pageResource = preload("uid://dsdqqqjjnuamf")
func startBattle(Rpack:battleClass)->void:
	var battle:Node
	var index:int = stackFindIndexByName(battlePage.name)
	if index == -1:
		battle = load(battlePage.sceneUID).instantiate()
	else:
		battle = pageStack[index]
	
	battle.setBattlePack(Rpack)
	
	pageStack.erase(battle)
	root.add_child(battle)
	
	var prev:Node = get_tree().current_scene
	get_tree().current_scene = battle
	pushPageToStack(prev)
	root.remove_child(prev)


###부스 운영용 임시 변수
var stg1:bool = false
var stg2:bool = false
var stg3:bool = false

func clearStage(Rnumber:int)->void: ##임무를 깼다고 적음. 캠페인 화면이 이걸 보고 다음 임무를 엶
	set("stg" + str(Rnumber), true)

var Random:RandomNumberGenerator = RandomNumberGenerator.new()




"""

var isDebug:bool = true

var GCR:GlobalConstantsResource
var GFCR:GlobalFieldConstantsResource


var settingFilePath:String = "res://settingFile.json" ##??하드코딩해도 되나
var settingOrganizationPath:String = "res://resources/scenes/settingWindow/settingOrganization.json"
var setingInitialized:bool = false #settingwindow 바꾸면서 같이 바꿔야함


func _ready()->void:
	GCR = preload("uid://cb5cggni2d752") ##하드코딩해도 되는지 모르겠음
	GFCR = preload("uid://wrvp2c7c7cq4")
	
	randomize() ##전역 랜덤 시드 생성 <-- 안쓸가능성 높음 그냥 rng쓸듯
	Random.randomize()
	
	root = get_tree().root
	currentScene = root.get_child(-1)
	#currentScene = root.current_scene #안되더라 그런 변수가 없대
	
	effectLayer = GCR.effectLayerScene.instantiate()
	add_child(effectLayer)
	
	settingWindow = GCR.settingWindowScene.instantiate()
	effectLayer.add_child(settingWindow)
	

#func toField(RPath:String)->void: ##battle 초기화하는 구조를 뭔가 개판으로 만들어놔서 참조하려고 일단 주요 코드 부분 살려놈
	#
	#var battleScene = ResourceLoader.load(RPath)
	#var battleInstance:battleClass = battleScene.instantiate()
	#currentScene.loadBattle(battleInstance)

func startFadeIn(timeReceived:float = 0.5)->void:
	effectLayer.startFadeIn(timeReceived)
	
func startFadeOut(timeReceived:float = 0.5)->void:
	effectLayer.startFadeOut(timeReceived)

func showSettingWindow()->void:
	settingWindow.showSelf()
	
func hideSettingWindow()->void:
	settingWindow.hideSelf()
"""
