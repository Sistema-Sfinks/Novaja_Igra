extends Control
@export var speakerName:Label
@export var line:Label
@export var portrait:TextureRect

var lineToDisplay:String

func _ready():
	speakerName.text = ""
	line.text = ""
	portrait.texture = null

func playLine():
	for i in range(0, lineToDisplay.length(), 1):
		line.text = lineToDisplay.left(i)
		await get_tree().create_timer(0.05).timeout
		
func setBox(Rname:String, Rline:String, Rportrait:Texture):
	visible = true
	speakerName.text = Rname
	lineToDisplay = Rline
	line.text = ""
	portrait.texture = Rportrait
	playLine()

func hideSelf():
	visible = false
	
