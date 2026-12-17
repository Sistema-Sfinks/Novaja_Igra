extends CanvasLayer
var bars:Array[settingBar]

func _ready():
	hideSelf()
	var childs:Array[Node] = $"%actualSettingVBoxContainer".get_children()
	for i in childs:
		if i is settingBar:
			bars.append(i)
	
func loadSetting():
	for i in bars:
		i.loadSetting()
	
func showSelf():
	loadSetting()
	visible = true
func hideSelf():
	visible = false
