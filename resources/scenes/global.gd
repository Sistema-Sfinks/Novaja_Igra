extends Node

var root = null
var currentScene = null

var isDebug:bool = true

var settingWindow:Control
var setingInitialized:bool = false
var resolution:Vector2i
var volume:float

const startSceneUid:String = "uid://bc8i7meqtx5sk"
const mainMenuUid:String = "uid://dqlmqwg61w0n0"
const campaignUid:String = "uid://cdvjn26ugjma"
const strategyUid:String = "uid://bo706v60o3l4m"

##var settingFilePath:String = OS.get_executable_path().get_base_dir().path_join("settingFile.json")
var settingFilePath:String = "res://settingFile.json"
const settingOrganizationPath:String = "res://resources/scenes/settingWindow/settingOrganization.json"

func _ready():
	root = get_tree().root
	currentScene = root.get_child(-1)
func replaceScene(uid):
	_differed_replaceScene.call_deferred(uid)
func _differed_replaceScene(uid):
	currentScene.queue_free()
	var sceneLoad = ResourceLoader.load(uid)
	currentScene = sceneLoad.instantiate()
	root.add_child(currentScene)
	get_tree().current_scene = currentScene

func _process(delta):
	if (isDebug):
		print(str(AudioServer.get_bus_volume_db(0)) + str(DisplayServer.window_get_size()))
