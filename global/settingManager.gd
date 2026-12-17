extends Node
const CONFIGPATH = "user://config.cfg"
const SETTINGPATH = "res://global/setting/"

var config:ConfigFile = ConfigFile.new()
var settings:Array[settingResource] = []

func saveConfig()->void:
	config.save(CONFIGPATH)

func _ready()->void:
	var dir:DirAccess = DirAccess.open(SETTINGPATH)
	var pathSettings:PackedStringArray = dir.get_files()
	for i in pathSettings:
		settings.append(load(SETTINGPATH+i))
	
	var isOK:Error = config.load(CONFIGPATH)
	
	for i in settings:
		i.setValue(config.get_value("config", i.settingName, i.getDefault()))
	
	if isOK != OK:
		saveConfig()
		
