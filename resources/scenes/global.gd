extends Node

var root = null
var currentScene = null
var currentSceneName:String
var previousSceneName:String

var isDebug:bool = true

const settingWindowUid = "uid://nmvi1rudikf2"
var settingWindow:Control
var setingInitialized:bool = false

var resolution:Vector2i
var volume:float

const startScreenUid:String = "uid://bc8i7meqtx5sk"
const mainMenuUid:String = "uid://dqlmqwg61w0n0"
const campaignUid:String = "uid://cdvjn26ugjma"
#const strategyUid:String = "uid://bo706v60o3l4m"
const fieldUid:String = "uid://ccek0b7g45y2r"
const deckOrganizationSceneUid = "uid://d0yevd2f3qsuo"
const statisticsUid = "uid://3guncmg8baev"

const globalEffectCanvasLayerUid:String = "uid://brf2vdci0goih"
var effectLayer:CanvasLayer

##var settingFilePath:String = OS.get_executable_path().get_base_dir().path_join("settingFile.json")
var settingFilePath:String = "res://settingFile.json"
const settingOrganizationPath:String = "res://resources/scenes/settingWindow/settingOrganization.json"

var Random = RandomNumberGenerator.new()
var BodyParts:Array[String] = ["head", "thorax", "stomach", "armR", "armL", "legR", "legL"]
##상수
const GlobalVojnikSpeed:float = 1.0
const VojniksControlAreasRenderDistance:int = 8 ##좌표거리가아닌 레이어 개수

func _ready()->void:
	randomize() ##전역 랜덤 시드 생성 <-- 안쓸가능성 높음 그냥 rng쓸듯
	Random.randomize()
	
	root = get_tree().root
	currentScene = root.get_child(-1)
	currentSceneName = "startScreen"
	var effectLayerScene = preload(globalEffectCanvasLayerUid)
	effectLayer = effectLayerScene.instantiate()
	add_child(effectLayer)
	
	var settingWindowScene = preload(settingWindowUid)
	settingWindow = settingWindowScene.instantiate()
	effectLayer.add_child(settingWindow)
	
func updatePreviousScene()->void:
	previousSceneName = currentSceneName
	
func replaceScene(uid)->void:
	updatePreviousScene()
	_differed_replaceScene.call_deferred(uid)
	
func toStartScreen()->void:
	replaceScene(startScreenUid)
	currentSceneName = "StartScreen"
	
func toMainMenu()->void:
	replaceScene(mainMenuUid)
	currentSceneName = "MainMenu"
	
func toCampaign()->void:
	replaceScene(campaignUid)
	currentSceneName = "Campaign"
	
func toDeckOrganizationScreen()->void:
	replaceScene(deckOrganizationSceneUid)
	currentSceneName = "DeckOrganizationScene"

func toStatistics()->void:
	replaceScene(statisticsUid)
	currentSceneName = "Statistics"
	
#func toStrategy():
	#replaceScene(strategyUid)
	#currentSceneName = "Strategy"
func toField(RPath:String)->void:
	##replaceScene(fieldUid)
	##replaceScene("uid://rm7usrkkpdm6")
	updatePreviousScene()
	currentScene.queue_free()
	var sceneLoad = ResourceLoader.load("uid://rm7usrkkpdm6")
	currentScene = sceneLoad.instantiate()
	root.add_child(currentScene)
	get_tree().current_scene = currentScene
	
	var battleScene = ResourceLoader.load(RPath)
	var battleInstance:battleClass = battleScene.instantiate()
	currentScene.loadBattle(battleInstance)
	
	currentSceneName = "Field"
	
func to_PreviousScene_()->void:
	Callable(self, "to" + previousSceneName).call()

func _differed_replaceScene(uid)->void:
	currentScene.queue_free()
	var sceneLoad = ResourceLoader.load(uid)
	currentScene = sceneLoad.instantiate()
	root.add_child(currentScene)
	get_tree().current_scene = currentScene

#func _process(delta)->void:
	#if (isDebug):
		#pass
		#print(str(AudioServer.get_bus_volume_db(0)) + str(DisplayServer.window_get_size()))

func startFadeIn(timeReceived)->void:
	effectLayer.startFadeIn(timeReceived)
	
func startFadeOut(timeReceived)->void:
	effectLayer.startFadeOut(timeReceived)

func showSettingWindow()->void:
	settingWindow.showSelf()
