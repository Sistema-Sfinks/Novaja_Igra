extends Node
##오토로드

var root = null
var isDebug:bool = true

var GCR:GlobalConstantsResource
var GFCR:GlobalFieldConstantsResource

var currentScene:Node = null
var settingWindow:Control
var effectLayer:CanvasLayer

var sceneStack:Array[Node]

var settingFilePath:String = "res://settingFile.json" ##??하드코딩해도 되나
var settingOrganizationPath:String = "res://resources/scenes/settingWindow/settingOrganization.json"
var setingInitialized:bool = false #settingwindow 바꾸면서 같이 바꿔야함

var Random:RandomNumberGenerator = RandomNumberGenerator.new()

###부스 운영용 임시 변수
var stg1:bool = false
var stg2:bool = false
var stg3:bool = false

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
	
func popSceneStack()->Node:
	if sceneStack.is_empty():
		return null
	startFadeOut()
	var adopted:Node = sceneStack.pop_back()
	root.add_child(adopted)
	currentScene.call_deferred("queue_free")
	currentScene = adopted
	###임시코드
	#adopted._enter_tree()
	return adopted
func pushSceneStack(orphan:Node)->void:
	sceneStack.push_back(orphan)
	root.remove_child(orphan)
	
func loadSceneNode(RNode:Node)->void:
	root.add_child(RNode)
	pushSceneStack(currentScene)
	currentScene = RNode
func loadScene(Rscene:PackedScene)->void:
	startFadeOut()
	var newScene:Node = Rscene.instantiate()
	loadSceneNode(newScene)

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
